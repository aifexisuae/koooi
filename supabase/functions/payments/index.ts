// payments Edge Function (FR-10, S10-03). Test money only.
//   POST { action: "start", order_id }      signed-in buyer: starts or resumes
//        payment for their own unpaid order and opens a provider session.
//   POST { action: "mock_pay", order_id, outcome: "success" | "fail" }
//        signed-in buyer, mock provider and PAYMENTS_TEST_MODE=true only:
//        builds and signs a provider event and sends it through the same
//        verification path as a real webhook.
//   POST { action: "refund", order_id, items?, reason, restock? }
//        shop manager (or as_admin: true, KOOOI admin with MFA): opens a refund (rules in request_refund) and asks the
//        provider; with the mock provider in test mode the confirmation is
//        signed and sent through the webhook path at once.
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
  if (event.type.startsWith("refund.")) {
    const { data, error } = await admin().rpc("record_refund_event", {
      p_provider: provider.id,
      p_event_id: event.eventId,
      p_event_type: event.type,
      p_refund: event.refundId,
      p_provider_ref: event.providerRef,
      p_amount_minor: event.amountMinor,
      p_digest: await sha256Hex(rawBody),
    });
    if (error) return json(500, { error: "record_failed" });
    return json(200, { outcome: data });
  }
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

type Opened = { refund_id: string; provider: string; payment_id: string; provider_ref: string | null; amount_minor: number; currency: string };

const signedMock = async (event: Record<string, unknown>) => {
  const secret = Deno.env.get("PAYMENTS_MOCK_SECRET") ?? "";
  const raw = JSON.stringify(event);
  return { raw, headers: new Headers({ [MOCK_SIGNATURE_HEADER]: await hmacSha256Hex(secret, raw) }) };
};

async function refund(
  // deno-lint-ignore no-explicit-any
  userClient: any,
  body: { order_id?: string; items?: unknown; reason?: string; restock?: boolean; as_admin?: boolean },
) {
  // As the shop manager (request_refund) or a KOOOI admin with MFA
  // (admin_refund): role, window, amounts and one-at-a-time are checked there.
  const { data: opened, error } = await userClient
    .rpc(body.as_admin === true ? "admin_refund" : "request_refund", {
      p_order: body.order_id,
      p_items: body.items ?? null,
      p_reason: body.reason ?? null,
      p_restock: body.restock === true,
    })
    .single() as { data: Opened | null; error: { code?: string } | null };
  if (error || !opened) {
    const code = error?.code;
    const reason = code === "42501" ? "not_allowed" : code === "55000" ? "not_refundable" : code === "23514" ? "too_much" : "bad_request";
    return json(409, { error: reason });
  }
  const provider = getProvider(opened.provider);
  if (!provider) return json(503, { error: "provider_unavailable" });
  const asked = await provider.createRefund({
    refundId: opened.refund_id,
    paymentRef: opened.provider_ref,
    amountMinor: opened.amount_minor,
    currency: opened.currency,
  });
  if (provider.id === "mock" && Deno.env.get("PAYMENTS_TEST_MODE") === "true") {
    const { raw, headers } = await signedMock({
      id: `mock_evt_${crypto.randomUUID()}`,
      type: "refund.succeeded",
      refund_id: opened.refund_id,
      provider_ref: asked.providerRef,
      amount_minor: opened.amount_minor,
    });
    return handleEvent("mock", raw, headers);
  }
  // Real providers confirm later through the webhook.
  return json(202, { refund_id: opened.refund_id, state: "processing" });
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

  const body = await req.json().catch(() => null) as {
    action?: string; order_id?: string; outcome?: string;
    items?: { item_id: string; qty: number }[] | null; reason?: string; restock?: boolean; as_admin?: boolean;
  } | null;
  if (!body?.order_id || !["start", "mock_pay", "refund"].includes(body.action ?? "")) {
    return json(400, { error: "bad_request" });
  }

  if (body.action === "refund") return refund(userClient, body);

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
  if (!Deno.env.get("PAYMENTS_MOCK_SECRET")) return json(503, { error: "provider_unavailable" });
  const { raw, headers } = await signedMock({
    id: `mock_evt_${crypto.randomUUID()}`,
    type: body.outcome === "fail" ? "payment.failed" : "payment.captured",
    payment_id: started.payment_id,
    provider_ref: `mock_${started.payment_id}`,
    amount_minor: started.amount_minor,
    currency: started.currency,
  });
  return handleEvent("mock", raw, headers);
});
