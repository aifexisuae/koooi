export const TIME_ZONE_COOKIE = "tz";

/** The pilot region's zone, when nothing says where the angler is. */
const FALLBACK = "Asia/Kolkata";

/** The first usable IANA zone name; these come from a cookie and a header. */
export function pickTimeZone(...candidates: (string | null | undefined)[]): string {
  for (const zone of candidates) {
    // Names only: offsets such as "+04:00" mean something else to Postgres.
    if (!zone || !/^[A-Za-z]+(\/[A-Za-z0-9_+-]+)*$/.test(zone)) continue;
    try {
      new Intl.DateTimeFormat("en", { timeZone: zone });
      return zone;
    } catch {
      // Not a zone this server knows.
    }
  }
  return FALLBACK;
}
