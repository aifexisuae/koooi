// payments Edge Function (FR-10, S10-03). Test money only.
//   POST { action: "start", order_id }      signed-in buyer: starts or resumes
//        payment for their own unpaid order and opens a provider session.
//   POST { action: "mock_pay", order_id, outcome: "success" | "fail" }
//        signed-in buyer, mock provider and PAYMENTS_TEST_MODE=true only:
//        builds and signs a provider event and sends it through the same
//        verification path as a real webhook.
//   POST ?webhook=<provider>                 provider webhook (no user token):
//        the raw body's signature is checked before anything else.
// The browser or app is never trusted to say a payment succeeded; the order
// changes only through record_payment_event (service role), which handles
// replays, late payments and amount mismatches.
import { createClient } from "npm:@supabase/supabase-js@2";

import { getProvider, hmacSha256Hex, MOCK_SIGNATURE_HEADER, sha256Hex } from "../_shared/payment-providers.ts";

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

const url = () => Deno.env.get("SUPABASE_URL")!;
const admin = () => createClient(url(), Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

async function handleEvent(providerId: string, rawBody: string, headers: Headers): Promise<Response> {
  const provider = getProvider(providerId);
  if (!provider) return json(404, { error: "unknown_provider" });
  if (!(await provider.verify(rawBody, headers))) return json(401, { error: "bad_signature" });
  const event = provider.parse(rawBody);
  if (!event) return json(400, { error: "bad_event" });
  const { data, error } = await admin().rpc("record_payment_event", {
    p_provider: provider.id,
    p_event_id: event.eventId,
    p_event_type: event.type,
    p_payment: event.paymentId,
    p_provider_ref: event.providerRef,
    p_amount_minor: event.amountMinor,
    p_currency: event.currency,
    p_digest: await sha256Hex(rawBody),
  });
  // A 5xx makes the provider retry; replays are safe.
  if (error) return json(500, { error: "record_failed" });
  return json(200, { outcome: data });
}

type Started = { payment_id: string; provider: string; amount_minor: number; currency: string; order_ref: string };

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });

  const webhook = new URL(req.url).searchParams.get("webhook");
  if (webhook) return handleEvent(webhook, await req.text(), req.headers);

  const userClient = createClient(url(), Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser();
  if (userError || !userData.user) return json(401, { error: "sign_in_required" });

  const body = await req.json().catch(() => null) as { action?: string; order_id?: string; outcome?: string } | null;
  if (!body?.order_id || (body.action !== "start" && body.action !== "mock_pay")) {
    return json(400, { error: "bad_request" });
  }

  // As the buyer: proves ownership, the order is unpaid and unexpired.
  const { data: started, error: startError } = await userClient
    .rpc("start_payment", { p_order: body.order_id })
    .single<Started>();
  if (startError || !started) {
    const reason = startError?.code === "55000" ? "order_closed" : startError?.code === "P0002" ? "not_found" : "unavailable";
    return json(409, { error: reason });
  }
  const provider = getProvider(started.provider);
  if (!provider) return json(503, { error: "provider_unavailable" });

  if (body.action === "start") {
    const session = await provider.createSession({
      paymentId: started.payment_id,
      amountMinor: started.amount_minor,
      currency: started.currency,
      orderRef: started.order_ref,
    });
    const { error: linkError } = await admin().rpc("link_payment_ref", {
      p_payment: started.payment_id,
      p_provider_ref: session.providerRef,
    });
    if (linkError) return json(500, { error: "link_failed" });
    return json(200, { payment_id: started.payment_id, provider: provider.id, checkout: session.client });
  }

  // mock_pay: test mode with the mock provider only.
  if (provider.id !== "mock" || Deno.env.get("PAYMENTS_TEST_MODE") !== "true") {
    return json(403, { error: "test_mode_only" });
  }
  const secret = Deno.env.get("PAYMENTS_MOCK_SECRET") ?? "";
  if (!secret) return json(503, { error: "provider_unavailable" });
  const raw = JSON.stringify({
    id: `mock_evt_${crypto.randomUUID()}`,
    type: body.outcome === "fail" ? "payment.failed" : "payment.captured",
    payment_id: started.payment_id,
    provider_ref: `mock_${started.payment_id}`,
    amount_minor: started.amount_minor,
    currency: started.currency,
  });
  const headers = new Headers({ [MOCK_SIGNATURE_HEADER]: await hmacSha256Hex(secret, raw) });
  return handleEvent("mock", raw, headers);
});
