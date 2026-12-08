// publish-post-photo Edge Function (FR-08, doc 02 media rules). POST JSON
// { "post_id": "..." } with the author's access token. For each uploaded
// original of the post's catch (at most four), the function downloads the
// original with the service role, re-encodes it (no EXIF or other
// metadata, longest edge 1600 px) and stores the copy in the private
// post-photos bucket, readable only while the post is public.
// The author is always the validated token's user (post_photo_sources
// checks ownership); the body only names the post.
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
  const body = await req.json().catch(() => null) as { post_id?: unknown } | null;
  const postId = typeof body?.post_id === "string" ? body.post_id : "";
  if (!UUID.test(postId)) return json(400, { error: "invalid_post" });

  const url = Deno.env.get("SUPABASE_URL")!;
  const userClient = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data: who } = await userClient.auth.getUser();
  if (!who.user) return json(401, { error: "sign_in_required" });

  const { data: sources, error } = await userClient.rpc("post_photo_sources", { p_post_id: postId });
  if (error) return json(409, { error: "refused" });
  const list = (sources ?? []) as { media_id: string; object_path: string; mime_type: string }[];

  const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  let attached = 0;
  for (const [i, src] of list.entries()) {
    if (src.mime_type !== "image/jpeg" && src.mime_type !== "image/png") continue;
    const { data: blob, error: dlError } = await admin.storage.from("catch-originals").download(src.object_path);
    if (dlError || !blob) continue;
    let out;
    try {
      out = await reencodeJpeg(new Uint8Array(await blob.arrayBuffer()));
    } catch {
      continue;
    }
    const path = `${postId}/${crypto.randomUUID()}.jpg`;
    const { error: upError } = await admin.storage.from("post-photos").upload(path, out.bytes, {
      contentType: "image/jpeg",
      upsert: false,
    });
    if (upError) continue;
    const { error: attachError } = await admin.rpc("attach_post_photo", {
      p_post_id: postId, p_object_path: path, p_width: out.width, p_height: out.height, p_sort: i,
    });
    if (attachError) {
      await admin.storage.from("post-photos").remove([path]);
      continue;
    }
    attached++;
  }
  return json(200, { attached, skipped: list.length - attached });
});
