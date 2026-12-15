import { cacheLife } from "next/cache";

import type { ConditionsResponse, WeekDay } from "@koooi/contracts";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

/**
 * Where the web Today's forecast is for until the browser shares a
 * position: the same default point the mobile app uses without GPS.
 */
export const defaultForecastPoint = { lat: 9.93, lng: 76.26 } as const;

/**
 * "Best days this week" (S14-01) from the get-conditions Edge Function,
 * cached for a few minutes. Empty while conditions.open_meteo is off, the
 * backend is not configured or the forecast is unavailable.
 */
export async function loadWeek(lat: number, lng: number): Promise<WeekDay[]> {
  "use cache";
  cacheLife("minutes");
  if (!publicDataAvailable) return [];
  try {
    const { data, error } = await createPublicClient().functions.invoke<ConditionsResponse>(
      "get-conditions",
      { body: { lat, lng } },
    );
    if (error || !data || !Array.isArray(data.week)) return [];
    return data.week;
  } catch {
    return [];
  }
}
