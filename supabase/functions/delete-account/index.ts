// delete-account Edge Function (privacy: right to erasure). POST JSON
// { "confirm": "DELETE" } with the user's access token. Steps:
// 1. prepare_account_deletion as the user: confirms, refuses staff accounts,
//    turns off share links, writes the audit entry and lists photo files.
// 2. With the service role: remove those photo files and the community
//    photo copies (post-photos), then delete the auth user. Every
//    user-owned table cascades from auth.users.
// The user id always comes from the validated token, never from the body.
import { createClient } from "npm:@supabase/supabase-js@2";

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

  const userClient = createClient(url, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: userData, error: userError } = await userClient.auth.getUser();
  if (userError || !userData.user) return json(401, { error: "sign_in_required" });

  const body = await req.json().catch(() => null);
  // Community copies are listed first: their rows go with the account.
  const { data: postPaths, error: postError } = await userClient.rpc("my_post_photo_paths");
  if (postError) return json(500, { error: "photo_cleanup_failed" });
  const { data: paths, error: prepError } = await userClient.rpc("prepare_account_deletion", {
    p_confirm: body?.confirm ?? null,
  });
  if (prepError) {
    const reason = prepError.code === "55000" ? "staff_account" : prepError.code === "22023" ? "confirm_required" : "refused";
    return json(409, { error: reason });
  }

  const admin = createClient(url, serviceKey);
  const files: string[] = Array.isArray(paths) ? paths : [];
  for (let i = 0; i < files.length; i += 100) {
    const { error } = await admin.storage.from("catch-originals").remove(files.slice(i, i + 100));
    if (error) return json(500, { error: "photo_cleanup_failed" });
  }
  const copies: string[] = Array.isArray(postPaths) ? postPaths : [];
  for (let i = 0; i < copies.length; i += 100) {
    const { error } = await admin.storage.from("post-photos").remove(copies.slice(i, i + 100));
    if (error) return json(500, { error: "photo_cleanup_failed" });
  }
  const { error: deleteError } = await admin.auth.admin.deleteUser(userData.user.id);
  if (deleteError) return json(500, { error: "delete_failed" });
  return json(200, { deleted: true });
});
