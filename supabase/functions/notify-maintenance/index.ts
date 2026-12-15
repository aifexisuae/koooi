// notify-maintenance Edge Function (S13-03). Scheduled daily at 07:00 UTC
// (12:30 IST); server callers only (see _shared/job-auth.ts). Writes one
// batched inbox reminder for each member whose gear upkeep is overdue or due
// today (queue_gear_reminders: same rule as the gear screen, the gear switch
// respected, once a day), then sends the pushes. Does nothing while the
// notifications.push flag is off.
import { createClient } from "npm:@supabase/supabase-js@2";

import { isJobCaller, json } from "../_shared/job-auth.ts";
import { drainPush } from "../_shared/push-drain.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!(await isJobCaller(req))) return json(401, { error: "unauthorized" });

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data, error } = await admin.rpc("queue_gear_reminders");
  if (error) return json(500, { error: "queue_failed" });
  return json(200, { queued: data ?? 0, push: await drainPush(admin) });
});
