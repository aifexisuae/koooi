// Town search for the home location (FR-01, FR-23): Open-Meteo geocoding,
// https://open-meteo.com/en/docs/geocoding-api, place data from GeoNames
// (CC BY 4.0). The free API is for non-commercial use, like the forecast.

/** A town anywhere in the world, as the apps show and save it. */
export interface FoundPlace {
  name: string;
  area: string;
  country: string;
  country_code: string;
  lat: number;
  lng: number;
}

/** The app's languages. The provider uses English where it has no translation. */
const LANGUAGES = new Set(["ml", "en", "hi", "ar"]);

/** The cleaned search text, or null when it can't be searched. */
export function searchText(raw: unknown): string | null {
  if (typeof raw !== "string") return null;
  const text = raw.trim().replace(/\s+/g, " ");
  return text.length >= 2 && text.length <= 80 ? text : null;
}

export function searchUrl(text: string, language: unknown): string {
  const lang = typeof language === "string" && LANGUAGES.has(language) ? language : "en";
  return "https://geocoding-api.open-meteo.com/v1/search?" +
    new URLSearchParams({ name: text, count: "10", language: lang, format: "json" });
}

/** Towns, areas and islands only (not airports or hills), at town level. */
export function parsePlaces(body: unknown): FoundPlace[] {
  const results = (body as { results?: unknown } | null)?.results;
  if (!Array.isArray(results)) return [];
  const str = (v: unknown) => (typeof v === "string" ? v.trim() : "");
  const places: FoundPlace[] = [];
  for (const r of results as Record<string, unknown>[]) {
    const name = str(r.name);
    const code = str(r.country_code).toUpperCase();
    if (!name || !/^[A-Z]{2}$/.test(code)) continue;
    if (!/^(PPL|ADM|ISL)/.test(str(r.feature_code))) continue;
    if (typeof r.latitude !== "number" || typeof r.longitude !== "number") continue;
    const place = {
      name,
      area: str(r.admin1),
      country: str(r.country) || code,
      country_code: code,
      lat: Math.round(r.latitude * 10) / 10,
      lng: Math.round(r.longitude * 10) / 10,
    };
    // A city and the area named after it look the same in a list.
    if (places.some((p) => p.name === name && p.area === place.area && p.country_code === code)) continue;
    places.push(place);
  }
  return places;
}
