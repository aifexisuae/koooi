// identify-fish Edge Function (FR-05). POST multipart form: `image` (file,
// JPEG, PNG or WebP, at most 5 MB), optional `catch_id` and `region`. Requires a signed-in user.
// Flow: begin_identification (kill switch, quota, budget, provider choice)
// -> provider call with timeout -> finish_identification (candidates are
// filtered to approved species). Returns { run_id }; the app then reads the
// candidates with my_identification(run_id) and shows them for the angler
// to confirm; nothing is auto-assigned.
import { createClient } from "npm:@supabase/supabase-js@2";

import { type CatalogueFish, providers } from "../_shared/fish-id-providers.ts";
import { imageType } from "../_shared/image-type.ts";
import { stripMetadata } from "../_shared/strip-metadata.ts";

// Under the AI provider's own limit; the app sends about 1 to 3 MB.
const MAX_BYTES = 5 * 1024 * 1024;
const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });

  const url = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const authHeader = req.headers.get("Authorization") ?? "";

  // Who is calling: validated by Auth, never taken from the body.
  const userClient = createClient(url, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser();
  if (userError || !userData.user) return json(401, { error: "sign_in_required" });

  const form = await req.formData().catch(() => null);
  const file = form?.get("image");
  if (!(file instanceof File)) return json(400, { error: "image_required" });
  if (file.size > MAX_BYTES) return json(413, { error: "image_too_large" });
  const original = new Uint8Array(await file.arrayBuffer());
  const mimeType = imageType(original);
  if (!mimeType) return json(415, { error: "unsupported_type" });
  // The provider gets the picture only: no GPS position, time or device.
  const image = stripMetadata(original, mimeType);
  if (!image) return json(415, { error: "unsupported_type" });
  const catchId = form?.get("catch_id")?.toString() || null;
  const region = form?.get("region")?.toString() || null;

  const admin = createClient(url, serviceKey);
  const { data: begun, error: beginError } = await admin
    .rpc("begin_identification", { p_user: userData.user.id, p_catch_id: catchId, p_region_code: region })
    .single<{ run_id: string; provider_key: string; model: string; timeout_ms: number }>();
  if (beginError || !begun) {
    // Stable reasons for the app: ai_disabled, quota, budget.
    return json(429, { error: beginError?.hint ?? "unavailable" });
  }

  const provider = providers[begun.provider_key];
  const started = Date.now();
  try {
    if (!provider) throw new Error("provider_not_installed");
    const { data: species, error: speciesError } = await admin
      .rpc("list_species", { p_locale: "en", p_region_code: region });
    if (speciesError) throw new Error("catalogue_failed");
    const catalogue = (species ?? []) as CatalogueFish[];
    const candidates = await Promise.race([
      provider({
        image,
        mimeType,
        model: begun.model,
        timeoutMs: begun.timeout_ms,
        catalogue,
      }),
      new Promise<never>((_, reject) => setTimeout(() => reject(new Error("timeout")), begun.timeout_ms)),
    ]);
    const { error: finishError } = await admin.rpc("finish_identification", {
      p_run_id: begun.run_id,
      p_status: "succeeded",
      p_candidates: candidates,
      p_latency_ms: Date.now() - started,
    });
    if (finishError) throw new Error("store_failed");
    return json(200, { run_id: begun.run_id });
  } catch (e) {
    console.error("identify-fish", begun.provider_key, e instanceof Error ? e.message : "unknown");
    const code = e instanceof Error && e.message === "timeout" ? "timeout" : "provider_error";
    await admin.rpc("finish_identification", {
      p_run_id: begun.run_id,
      p_status: "failed",
      p_latency_ms: Date.now() - started,
      p_error_code: code,
    });
    return json(502, { error: code, run_id: begun.run_id });
  }
});
