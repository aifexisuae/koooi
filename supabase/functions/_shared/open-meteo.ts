// Open-Meteo client (https://open-meteo.com, data CC BY 4.0; the free API is
// for non-commercial use, so a paid plan or another provider is needed
// before launch). Returns one normalised payload so the provider can be
// swapped without changing the apps.

export type Conditions = {
  source: "open-meteo";
  attribution: string;
  fetched_at: string;
  timezone: string;
  current: {
    temp_c: number | null;
    wind_kmh: number | null;
    wind_dir_deg: number | null;
    precip_mm: number | null;
    cloud_pct: number | null;
  };
  daily: { date: string; sunrise: string; sunset: string; rain_chance_pct: number | null }[];
  marine: { wave_m: number | null; wave_period_s: number | null; sea_temp_c: number | null } | null;
  // Turning points of the modelled sea level over the next two days, local
  // wall-clock times. A model, not an official tide table.
  tides: Tide[];
};

export type Tide = { time: string; kind: "high" | "low"; height_m: number };

// High and low water from an hourly sea level series: a point higher (or
// lower) than both neighbours, ignoring flat wiggles under 5 cm.
export function tideTurns(times: unknown[], levels: unknown[]): Tide[] {
  const out: Tide[] = [];
  for (let i = 1; i < levels.length - 1; i++) {
    const [a, b, c] = [num(levels[i - 1]), num(levels[i]), num(levels[i + 1])];
    if (a === null || b === null || c === null) continue;
    const kind = b > a && b >= c ? "high" : b < a && b <= c ? "low" : null;
    if (!kind) continue;
    const prev = out[out.length - 1];
    if (prev && Math.abs(prev.height_m - b) < 0.05) continue;
    out.push({ time: String(times[i]), kind, height_m: Math.round(b * 100) / 100 });
  }
  return out;
}

type Json = Record<string, unknown>;
const num = (v: unknown) => (typeof v === "number" && Number.isFinite(v) ? v : null);
const arr = (v: unknown) => (Array.isArray(v) ? v : []);

async function getJson(url: string, timeoutMs: number): Promise<Json> {
  const res = await fetch(url, { signal: AbortSignal.timeout(timeoutMs) });
  if (!res.ok) throw new Error(`open-meteo ${res.status}`);
  return (await res.json()) as Json;
}

export async function fetchConditions(lat: number, lng: number, timeoutMs = 6000): Promise<Conditions> {
  const at = `latitude=${lat}&longitude=${lng}&timezone=auto`;
  const forecast = await getJson(
    `https://api.open-meteo.com/v1/forecast?${at}&forecast_days=3` +
      "&current=temperature_2m,wind_speed_10m,wind_direction_10m,precipitation,cloud_cover" +
      "&daily=sunrise,sunset,precipitation_probability_max",
    timeoutMs,
  );
  // Inland cells have no marine data; the forecast still counts.
  const marine = await getJson(
    `https://marine-api.open-meteo.com/v1/marine?${at}&forecast_days=2` +
      "&current=wave_height,wave_period,sea_surface_temperature&hourly=sea_level_height_msl",
    timeoutMs,
  ).catch(() => null);

  const cur = (forecast.current ?? {}) as Json;
  const daily = (forecast.daily ?? {}) as Json;
  const mcur = (marine?.current ?? null) as Json | null;
  const wave = mcur ? num(mcur.wave_height) : null;
  const hourly = (marine?.hourly ?? {}) as Json;
  return {
    source: "open-meteo",
    attribution: "Weather data by Open-Meteo.com (CC BY 4.0)",
    fetched_at: new Date().toISOString(),
    timezone: typeof forecast.timezone === "string" ? forecast.timezone : "UTC",
    current: {
      temp_c: num(cur.temperature_2m),
      wind_kmh: num(cur.wind_speed_10m),
      wind_dir_deg: num(cur.wind_direction_10m),
      precip_mm: num(cur.precipitation),
      cloud_pct: num(cur.cloud_cover),
    },
    daily: arr(daily.time).map((d, i) => ({
      date: String(d),
      sunrise: String(arr(daily.sunrise)[i] ?? ""),
      sunset: String(arr(daily.sunset)[i] ?? ""),
      rain_chance_pct: num(arr(daily.precipitation_probability_max)[i]),
    })),
    marine:
      mcur && wave !== null
        ? { wave_m: wave, wave_period_s: num(mcur.wave_period), sea_temp_c: num(mcur.sea_surface_temperature) }
        : null,
    tides: tideTurns(arr(hourly.time), arr(hourly.sea_level_height_msl)),
  };
}
