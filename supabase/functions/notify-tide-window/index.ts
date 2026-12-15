// notify-tide-window Edge Function (S13-03). Scheduled daily at 16:00 UTC
// (21:30 in India, 20:00 in the UAE: the evening before); server callers only
// (see _shared/job-auth.ts). For each home place (a 0.1 degree cell, any
// country) with members who have a device and the tides switch on
// (tide_alert_cells), reads the forecast through the shared conditions cache
// (so the conditions.open_meteo kill switch applies), finds tomorrow's
// fishing window in the place's own time zone (_shared/tide-window.ts) and,
// when there is one, writes the alert to those members' inboxes
// (queue_tide_alerts, once a day), then sends the pushes. Inland places have
// no tide and get nothing. Does nothing while the notifications.push flag is
// off.
import { createClient } from "npm:@supabase/supabase-js@2";

import { isJobCaller, json } from "../_shared/job-auth.ts";
import { type Conditions, fetchConditions } from "../_shared/open-meteo.ts";
import { drainPush } from "../_shared/push-drain.ts";
import { fishingWindow, tomorrowIn } from "../_shared/tide-window.ts";

type Cell = { lat: number; lng: number; members: number };

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  if (!(await isJobCaller(req))) return json(401, { error: "unauthorized" });

  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data, error } = await admin.rpc("tide_alert_cells");
  if (error) return json(500, { error: "cells_failed" });

  const outcome: Record<string, number> = {};
  const count = (k: string) => (outcome[k] = (outcome[k] ?? 0) + 1);
  let queued = 0;
  for (const c of (data ?? []) as Cell[]) {
    const { data: begun, error: beginError } = await admin
      .rpc("begin_conditions", { p_lat: c.lat, p_lng: c.lng })
      .single<{ cell: string; lat: number; lng: number; payload: Conditions | null }>();
    if (beginError || !begun) {
      count("conditions_unavailable");
      continue;
    }
    let forecast = begun.payload;
    if (!forecast) {
      try {
        forecast = await fetchConditions(begun.lat, begun.lng);
        await admin.rpc("store_conditions", { p_cell: begun.cell, p_payload: forecast });
      } catch {
        count("provider_error");
        continue;
      }
    }

    let day: string;
    try {
      day = tomorrowIn(forecast.timezone || "UTC");
    } catch {
      day = tomorrowIn("UTC");
    }
    const window = fishingWindow(forecast.hourly ?? [], forecast.tides ?? [], day);
    if (!window) {
      count("no_window");
      continue;
    }
    const { data: n, error: queueError } = await admin.rpc("queue_tide_alerts", {
      p_lat: c.lat,
      p_lng: c.lng,
      p_day: day,
      p_start: window.start,
      p_end: window.end,
    });
    if (queueError) {
      count("queue_failed");
      continue;
    }
    count("window");
    queued += (n as number | null) ?? 0;
  }

  // Counts only: no places or positions in the response or the logs.
  return json(200, { queued, places: outcome, push: await drainPush(admin) });
});
