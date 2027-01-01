// identify-gear Edge Function (S12-02). POST JSON
// { image_base64: string } (JPEG, PNG or WebP) from a signed-in user; the
// image is at most 5 MB and is not stored.
// Flow: begin_gear_scan (gear.ai_scan kill switch, quota, budget, provider
// choice) -> provider call with timeout -> finish_gear_scan (suggestion
// cleaned to known fields). Returns { run_id, suggestion }; the app fills
// its add-gear form with it, marks the filled fields, and the angler
// confirms or edits before anything is saved.
import { createClient } from "npm:@supabase/supabase-js@2";

import { gearProviders } from "../_shared/gear-scan-providers.ts";
import { imageType } from "../_shared/image-type.ts";
import { stripMetadata } from "../_shared/strip-metadata.ts";

const MAX_BYTES = 5 * 1024 * 1024;
const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

function decode(base64: string): Uint8Array | null {
  try {
    const binary = atob(base64.replace(/^data:[^,]*,/, "").replace(/\s/g, ""));
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
    return bytes;
  } catch {
    return null;
  }
}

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

  // Reject oversized bodies before parsing (base64 is about 4/3 of the bytes).
  const length = Number(req.headers.get("content-length") ?? "0");
  if (length > Math.ceil(MAX_BYTES * 1.4) + 1024) return json(413, { error: "image_too_large" });
  const body = await req.json().catch(() => null) as
    | { image_base64?: unknown }
    | null;
  if (typeof body?.image_base64 !== "string" || body.image_base64.length === 0) {
    return json(400, { error: "image_required" });
  }
  if (body.image_base64.length > Math.ceil(MAX_BYTES * 1.4)) return json(413, { error: "image_too_large" });
  const original = decode(body.image_base64);
  if (!original) return json(400, { error: "image_invalid" });
  if (original.length > MAX_BYTES) return json(413, { error: "image_too_large" });
  const mimeType = imageType(original);
  if (!mimeType) return json(415, { error: "unsupported_type" });
  // The provider gets the picture only: no GPS position, time or device.
  const image = stripMetadata(original, mimeType);
  if (!image) return json(415, { error: "unsupported_type" });

  const admin = createClient(url, serviceKey);
  const { data: begun, error: beginError } = await admin
    .rpc("begin_gear_scan", { p_user: userData.user.id })
    .single<{ run_id: string; provider_key: string; model: string; timeout_ms: number }>();
  if (beginError || !begun) {
    // Stable reasons for the app: ai_disabled, quota, budget.
    return json(429, { error: beginError?.hint ?? "unavailable" });
  }

  const provider = gearProviders[begun.provider_key];
  const started = Date.now();
  try {
    if (!provider) throw new Error("provider_not_installed");
    const suggestion = await Promise.race([
      provider({ image, mimeType, model: begun.model, timeoutMs: begun.timeout_ms }),
      new Promise<never>((_, reject) => setTimeout(() => reject(new Error("timeout")), begun.timeout_ms)),
    ]);
    const { data: clean, error: finishError } = await admin.rpc("finish_gear_scan", {
      p_run_id: begun.run_id,
      p_status: "succeeded",
      p_result: suggestion,
      p_latency_ms: Date.now() - started,
    });
    if (finishError) throw new Error("store_failed");
    return json(200, { run_id: begun.run_id, suggestion: clean });
  } catch (e) {
    console.error("identify-gear", begun.provider_key, e instanceof Error ? e.message : "unknown");
    const code = e instanceof Error && e.message === "timeout" ? "timeout" : "provider_error";
    await admin.rpc("finish_gear_scan", {
      p_run_id: begun.run_id,
      p_status: "failed",
      p_latency_ms: Date.now() - started,
      p_error_code: code,
    });
    return json(502, { error: code, run_id: begun.run_id });
  }
});
