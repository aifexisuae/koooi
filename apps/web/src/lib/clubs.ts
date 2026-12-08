import { connection } from "next/server";

import type { Locale } from "@/i18n/config";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

/** True when the clubs.events flag is on and a backend is configured. */
export async function clubsLive(): Promise<boolean> {
  if (!publicDataAvailable) return false;
  await connection();
  const { data } = await createPublicClient().rpc("get_flags", {});
  return (data ?? []).some((f) => f.key === "clubs.events" && f.enabled);
}

/** Open and finished public events (verified clubs only; the database decides). */
export async function loadEvents(locale: Locale) {
  const { data } = await createPublicClient().rpc("list_events", { p_locale: locale });
  return data ?? [];
}

export type PublicEvent = Awaited<ReturnType<typeof loadEvents>>[number];
