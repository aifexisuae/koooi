// send-notification Edge Function (S13-02). POST from the schedule (every
// minute) or another server function only: Authorization: Bearer <service
// role key or NOTIFY_CRON_SECRET>. Sends every pending inbox notification to
// the member's devices through FCM (see _shared/push-drain.ts). Nothing is
// sent while the notifications.push flag is off. Returns the counts, or
// 503 { error: "fcm_not_configured" } until the Firebase secrets are set.
// There is no free-text input: what is sent is always an inbox row written
// by the database, rendered in the member's language.
import { createClient } from "npm:@supabase/supabase-js@2";

import { isJobCaller, json } from "../_shared/job-auth.ts";
import { drainPush } from "../_shared/push-drain.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!(await isJobCaller(req))) return json(401, { error: "unauthorized" });

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const result = await drainPush(admin);
  if ("error" in result) return json(result.error === "fcm_not_configured" ? 503 : 500, result);
  return json(200, result);
});
