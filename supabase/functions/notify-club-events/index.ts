// notify-club-events Edge Function (S13-03). Scheduled daily at 08:00 UTC
// (13:30 IST); server callers only (see _shared/job-auth.ts). Reminds club
// members and registered anglers of published events that start tomorrow in
// the event's local time (queue_event_reminders: clubs switch respected, once
// per event), then sends the pushes. Does nothing while the
// notifications.push flag is off.
import { createClient } from "npm:@supabase/supabase-js@2";

import { isJobCaller, json } from "../_shared/job-auth.ts";
import { drainPush } from "../_shared/push-drain.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!(await isJobCaller(req))) return json(401, { error: "unauthorized" });

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data, error } = await admin.rpc("queue_event_reminders");
  if (error) return json(500, { error: "queue_failed" });
  return json(200, { queued: data ?? 0, push: await drainPush(admin) });
});
