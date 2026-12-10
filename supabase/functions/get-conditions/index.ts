// get-conditions Edge Function (FR-04). POST JSON { lat, lng }. Any app
// caller (guest or signed in). The position is rounded to a 0.1 degree grid
// cell before anything else; only the cell centre is sent to the provider,
// and one cached forecast per cell is shared for conditions.cache_minutes.
// Returns the normalised 16-day forecast with hourly swell (contract:
// ConditionsResponse in packages/contracts), or 503 { error: "conditions_disabled" }
// while the conditions.open_meteo flag is off.
import { createClient } from "npm:@supabase/supabase-js@2";

import { fetchConditions } from "../_shared/open-meteo.ts";

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  const body = await req.json().catch(() => null) as { lat?: unknown; lng?: unknown } | null;
  const lat = Number(body?.lat);
  const lng = Number(body?.lng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) {
    return json(400, { error: "invalid_coordinates" });
  }

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data: begun, error } = await admin
    .rpc("begin_conditions", { p_lat: lat, p_lng: lng })
    .single<{ cell: string; lat: number; lng: number; payload: unknown }>();
  if (error || !begun) {
    return json(503, { error: error?.hint === "conditions_disabled" ? "conditions_disabled" : "unavailable" });
  }
  if (begun.payload) return json(200, begun.payload);

  try {
    const fresh = await fetchConditions(begun.lat, begun.lng);
    await admin.rpc("store_conditions", { p_cell: begun.cell, p_payload: fresh });
    return json(200, fresh);
  } catch {
    return json(502, { error: "provider_error" });
  }
});
