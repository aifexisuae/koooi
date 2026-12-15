// Tomorrow's fishing window at a home place (S13-03): the first tide turn in
// daylight (05:00 to 19:59 local) where the hour before, the hour of and the
// hour after the turn all have swell under 1.5 m and wind under 20 km/h. The
// window is an hour either side of the turn (turns come at 15-minute steps).
// Inland points have no marine data and never get a window. The forecast is
// a model, not an official tide table. Kept free of imports for unit tests.

export type WindowHour = { time: string; wind_kmh: number | null; swell_wave_height_m: number | null };
export type WindowTide = { time: string; kind: "high" | "low" };
export type FishingWindow = { start: string; end: string };

export const MAX_SWELL_M = 1.5;
export const MAX_WIND_KMH = 20;
const FIRST_HOUR = 5;
const LAST_HOUR = 19;

const pad = (n: number) => String(n).padStart(2, "0");

export function fishingWindow(
  hourly: WindowHour[],
  tides: WindowTide[],
  day: string,
): FishingWindow | null {
  const byTime = new Map(hourly.map((h) => [h.time.slice(0, 16), h]));
  for (const t of tides) {
    if (!t.time.startsWith(day)) continue;
    const hour = Number(t.time.slice(11, 13));
    if (!Number.isInteger(hour) || hour < FIRST_HOUR || hour > LAST_HOUR) continue;
    const calm = [hour - 1, hour, hour + 1].every((h) => {
      const r = byTime.get(`${day}T${pad(h)}:00`);
      return r !== undefined && r.wind_kmh !== null && r.swell_wave_height_m !== null &&
        r.wind_kmh < MAX_WIND_KMH && r.swell_wave_height_m < MAX_SWELL_M;
    });
    if (calm) {
      const minute = Number(t.time.slice(14, 16)) || 0;
      return { start: `${pad(hour - 1)}:${pad(minute)}`, end: `${pad(hour + 1)}:${pad(minute)}` };
    }
  }
  return null;
}

/// The calendar date after `now` in a time zone (the forecast's own, so it
/// works in any country), as YYYY-MM-DD.
export function tomorrowIn(timeZone: string, now = new Date()): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(now);
  const d = new Date(`${parts}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + 1);
  return d.toISOString().slice(0, 10);
}
