// entry-photo Edge Function (FR-09, S9-07). POST JSON
// { "entry_id": "...", "n": 0 } with an organiser's access token. Returns
// photo n of that event entry as a freshly encoded JPEG (no EXIF or other
// metadata, longest edge 1200 px). entry_photo_sources decides who may see
// which originals; originals never leave the server and nothing is stored.
import { createClient } from "npm:@supabase/supabase-js@2";

import { reencodeJpeg } from "../_shared/reencode.ts";

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  const body = await req.json().catch(() => null) as { entry_id?: unknown; n?: unknown } | null;
  const entryId = typeof body?.entry_id === "string" ? body.entry_id : "";
  const n = typeof body?.n === "number" && Number.isInteger(body.n) ? body.n : -1;
  if (!UUID.test(entryId) || n < 0 || n > 5) return json(400, { error: "invalid_request" });

  const url = Deno.env.get("SUPABASE_URL")!;
  const userClient = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: who } = await userClient.auth.getUser();
  if (!who.user) return json(401, { error: "sign_in_required" });

  const { data: sources, error } = await userClient.rpc("entry_photo_sources", { p_entry: entryId });
  if (error) return json(error.code === "P0002" ? 404 : 403, { error: "refused" });
  const src = ((sources ?? []) as { object_path: string; mime_type: string }[])[n];
  if (!src) return json(404, { error: "no_photo" });
  if (src.mime_type !== "image/jpeg" && src.mime_type !== "image/png") {
    return json(415, { error: "unsupported_image" });
  }

  const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data: blob, error: dlError } = await admin.storage.from("catch-originals").download(src.object_path);
  if (dlError || !blob) return json(404, { error: "no_photo" });
  let out;
  try {
    out = await reencodeJpeg(new Uint8Array(await blob.arrayBuffer()), 1200);
  } catch {
    return json(415, { error: "unsupported_image" });
  }
  return new Response(out.bytes, {
    status: 200,
    headers: { "content-type": "image/jpeg", "cache-control": "private, max-age=300" },
  });
});
