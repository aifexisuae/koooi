// search-places Edge Function (FR-01, FR-23). POST JSON { query, language }
// from a signed-in user. Finds towns anywhere in the world for the home
// location. Only the typed text goes to the provider: no user id and no
// position. Nothing is stored or logged. Returns { places: FoundPlace[] },
// or 503 { error: "search_disabled" } while the places.search flag is off.
import { createClient } from "npm:@supabase/supabase-js@2";

import { parsePlaces, searchText, searchUrl } from "../_shared/place-search.ts";

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });

  const url = Deno.env.get("SUPABASE_URL")!;
  const userClient = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser();
  if (userError || !userData.user) return json(401, { error: "sign_in_required" });

  const body = await req.json().catch(() => null) as { query?: unknown; language?: unknown } | null;
  const text = searchText(body?.query);
  if (!text) return json(400, { error: "invalid_query" });

  const { data: flags, error: flagError } = await userClient.rpc("get_flags");
  const on = (flags as { key: string; enabled: boolean }[] | null)
    ?.some((f) => f.key === "places.search" && f.enabled);
  if (flagError || !on) return json(503, { error: "search_disabled" });

  try {
    const res = await fetch(searchUrl(text, body?.language), { signal: AbortSignal.timeout(8000) });
    if (!res.ok) throw new Error(`geocoding ${res.status}`);
    return json(200, { places: parsePlaces(await res.json()) });
  } catch {
    return json(502, { error: "provider_error" });
  }
});
