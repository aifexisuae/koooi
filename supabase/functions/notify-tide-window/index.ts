// notify-tide-window Edge Function (S13-03). Scheduled daily at 16:00 UTC
// (21:30 IST, the evening before); server callers only (see
// _shared/job-auth.ts). For each district with members who have a device and
// the tides switch on (tide_alert_regions), reads tomorrow's forecast for a
// point inside the district through the shared conditions cache (so the
// conditions.open_meteo kill switch applies), finds the fishing window (see
// _shared/tide-window.ts) and, when there is one, writes the alert to those
// members' inboxes (queue_tide_alerts, once a day) and sends the pushes.
// Does nothing while the notifications.push flag is off.
import { createClient } from "npm:@supabase/supabase-js@2";

import { isJobCaller, json } from "../_shared/job-auth.ts";
import { type Conditions, fetchConditions } from "../_shared/open-meteo.ts";
import { drainPush } from "../_shared/push-drain.ts";
import { fishingWindow, tomorrowIn } from "../_shared/tide-window.ts";

type Region = { region_id: string; code: string; time_zone: string; lat: number; lng: number };

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!(await isJobCaller(req))) return json(401, { error: "unauthorized" });

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data, error } = await admin.rpc("tide_alert_regions");
  if (error) return json(500, { error: "regions_failed" });

  const summary: Record<string, string> = {};
  let queued = 0;
  for (const r of (data ?? []) as Region[]) {
    const { data: begun, error: beginError } = await admin
      .rpc("begin_conditions", { p_lat: r.lat, p_lng: r.lng })
      .single<{ cell: string; lat: number; lng: number; payload: Conditions | null }>();
    if (beginError || !begun) {
      summary[r.code] = "conditions_unavailable";
      continue;
    }
    let forecast = begun.payload;
    if (!forecast) {
      try {
        forecast = await fetchConditions(begun.lat, begun.lng);
        await admin.rpc("store_conditions", { p_cell: begun.cell, p_payload: forecast });
      } catch {
        summary[r.code] = "provider_error";
        continue;
      }
    }

    const day = tomorrowIn(r.time_zone);
    const window = fishingWindow(forecast.hourly ?? [], forecast.tides ?? [], day);
    if (!window) {
      summary[r.code] = "no_window";
      continue;
    }
    const { data: n, error: queueError } = await admin.rpc("queue_tide_alerts", {
      p_region: r.region_id,
      p_day: day,
      p_start: window.start,
      p_end: window.end,
    });
    if (queueError) {
      summary[r.code] = "queue_failed";
      continue;
    }
    queued += (n as number | null) ?? 0;
    summary[r.code] = `${window.start}-${window.end}`;
  }

  return json(200, { queued, districts: summary, push: await drainPush(admin) });
});
