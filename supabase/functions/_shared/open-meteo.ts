// Open-Meteo client (https://open-meteo.com, data CC BY 4.0; the free API is
// for non-commercial use, so a paid plan or another provider is needed
// before launch). Returns one normalised payload so the provider can be
// swapped without changing the apps.

import { scoreWeek, WEEK_DAYS, type WeekDay } from "./fishing-week.ts";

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
    weather_code: number | null;
  };
  daily: {
    date: string;
    sunrise: string;
    sunset: string;
    rain_chance_pct: number | null;
    temp_max_c: number | null;
    temp_min_c: number | null;
    wind_max_kmh: number | null;
    wind_dir_deg: number | null;
    weather_code: number | null;
    wave_height_max_m: number | null;
    wave_period_max_s: number | null;
    wave_direction_deg: number | null;
    swell_wave_height_max_m: number | null;
    swell_wave_period_max_s: number | null;
    swell_wave_direction_deg: number | null;
  }[];
  marine: {
    wave_m: number | null;
    wave_period_s: number | null;
    wave_direction_deg: number | null;
    swell_wave_height_m: number | null;
    swell_wave_period_s: number | null;
    swell_wave_direction_deg: number | null;
    sea_temp_c: number | null;
  } | null;
  // Every hour of the forecast window (local wall-clock times, from
  // midnight today). Marine fields are null inland and past the end of
  // the wave model (about 8 to 10 days out).
  hourly: Hour[];
  // Turning points of the modelled sea level for as far as the model goes
  // (about 10 days), local wall-clock times. A model, not an official tide
  // table.
  tides: Tide[];
  // The hourly modelled sea level behind those turning points, for a chart.
  tide_curve: { time: string; height_m: number }[];
  // "Best days this week" (S14-01): a score for each of the next 7 days.
  week: WeekDay[];
};

export type Hour = {
  time: string;
  temp_c: number | null;
  wind_kmh: number | null;
  wind_dir_deg: number | null;
  rain_chance_pct: number | null;
  weather_code: number | null;
  wave_height_m: number | null;
  wave_period_s: number | null;
  wave_direction_deg: number | null;
  swell_wave_height_m: number | null;
  swell_wave_period_s: number | null;
  swell_wave_direction_deg: number | null;
};

/// Days of forecast asked for: the most Open-Meteo gives.
export const FORECAST_DAYS = 16;

/// Hours of sea level kept for the tide chart and turns: the length of the
/// provider's tide model. The apps scroll through at least a week of it.
const TIDE_HOURS = 10 * 24;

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

// Hourly sea level as chart points, skipping hours the model left empty.
export function tideCurve(times: unknown[], levels: unknown[]): { time: string; height_m: number }[] {
  const out: { time: string; height_m: number }[] = [];
  for (let i = 0; i < levels.length; i++) {
    const h = num(levels[i]);
    if (h === null || typeof times[i] !== "string") continue;
    out.push({ time: times[i] as string, height_m: Math.round(h * 100) / 100 });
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

const MARINE_FIELDS =
  "wave_height,wave_period,wave_direction,swell_wave_height,swell_wave_period,swell_wave_direction";

export async function fetchConditions(lat: number, lng: number, timeoutMs = 6000): Promise<Conditions> {
  const at = `latitude=${lat}&longitude=${lng}&timezone=auto&forecast_days=${FORECAST_DAYS}`;
  const forecast = await getJson(
    `https://api.open-meteo.com/v1/forecast?${at}` +
      "&current=temperature_2m,wind_speed_10m,wind_direction_10m,precipitation,cloud_cover,weather_code" +
      "&hourly=temperature_2m,wind_speed_10m,wind_direction_10m,precipitation_probability,weather_code" +
      "&daily=sunrise,sunset,precipitation_probability_max,temperature_2m_max,temperature_2m_min" +
      ",wind_speed_10m_max,wind_direction_10m_dominant,weather_code",
    timeoutMs,
  );
  // Inland cells have no marine data; the forecast still counts.
  const marine = await getJson(
    `https://marine-api.open-meteo.com/v1/marine?${at}` +
      `&current=${MARINE_FIELDS},sea_surface_temperature` +
      `&hourly=${MARINE_FIELDS},sea_level_height_msl` +
      "&daily=wave_height_max,wave_period_max,wave_direction_dominant" +
      ",swell_wave_height_max,swell_wave_period_max,swell_wave_direction_dominant",
    timeoutMs,
  ).catch(() => null);
  return normaliseConditions(forecast, marine, new Date());
}

/** The provider's two responses as one payload. Pure, for tests. */
export function normaliseConditions(forecast: Json, marine: Json | null, now: Date): Conditions {
  const cur = (forecast.current ?? {}) as Json;
  const daily = (forecast.daily ?? {}) as Json;
  const fh = (forecast.hourly ?? {}) as Json;
  const mcur = (marine?.current ?? null) as Json | null;
  const wave = mcur ? num(mcur.wave_height) : null;
  const mh = (marine?.hourly ?? {}) as Json;
  const md = (marine?.daily ?? {}) as Json;
  // Marine rows by time, so the two series line up even if one is shorter.
  const mAt = new Map(arr(mh.time).map((t, i) => [String(t), i]));
  const mDay = new Map(arr(md.time).map((t, i) => [String(t), i]));
  const at = (key: string, i: number | undefined, src: Json) => (i === undefined ? null : num(arr(src[key])[i]));
  const seaTimes = arr(mh.time).slice(0, TIDE_HOURS);
  const seaLevels = arr(mh.sea_level_height_msl).slice(0, TIDE_HOURS);
  const weekTides = marine && arr(mh.sea_level_height_msl).some((v) => num(v) !== null)
    ? tideTurns(arr(mh.time).slice(0, WEEK_DAYS * 24), arr(mh.sea_level_height_msl).slice(0, WEEK_DAYS * 24))
    : null;
  const days = arr(daily.time).map((d, i) => {
    const m = mDay.get(String(d));
    return {
      date: String(d),
      sunrise: String(arr(daily.sunrise)[i] ?? ""),
      sunset: String(arr(daily.sunset)[i] ?? ""),
      rain_chance_pct: num(arr(daily.precipitation_probability_max)[i]),
      temp_max_c: num(arr(daily.temperature_2m_max)[i]),
      temp_min_c: num(arr(daily.temperature_2m_min)[i]),
      wind_max_kmh: num(arr(daily.wind_speed_10m_max)[i]),
      wind_dir_deg: num(arr(daily.wind_direction_10m_dominant)[i]),
      weather_code: num(arr(daily.weather_code)[i]),
      wave_height_max_m: at("wave_height_max", m, md),
      wave_period_max_s: at("wave_period_max", m, md),
      wave_direction_deg: at("wave_direction_dominant", m, md),
      swell_wave_height_max_m: at("swell_wave_height_max", m, md),
      swell_wave_period_max_s: at("swell_wave_period_max", m, md),
      swell_wave_direction_deg: at("swell_wave_direction_dominant", m, md),
    };
  });
  return {
    source: "open-meteo",
    attribution: "Weather data by Open-Meteo.com (CC BY 4.0)",
    fetched_at: now.toISOString(),
    timezone: typeof forecast.timezone === "string" ? forecast.timezone : "UTC",
    current: {
      temp_c: num(cur.temperature_2m),
      wind_kmh: num(cur.wind_speed_10m),
      wind_dir_deg: num(cur.wind_direction_10m),
      precip_mm: num(cur.precipitation),
      cloud_pct: num(cur.cloud_cover),
      weather_code: num(cur.weather_code),
    },
    daily: days,
    hourly: arr(fh.time).map((t, i) => {
      const m = mAt.get(String(t));
      return {
        time: String(t),
        temp_c: num(arr(fh.temperature_2m)[i]),
        wind_kmh: num(arr(fh.wind_speed_10m)[i]),
        wind_dir_deg: num(arr(fh.wind_direction_10m)[i]),
        rain_chance_pct: num(arr(fh.precipitation_probability)[i]),
        weather_code: num(arr(fh.weather_code)[i]),
        wave_height_m: at("wave_height", m, mh),
        wave_period_s: at("wave_period", m, mh),
        wave_direction_deg: at("wave_direction", m, mh),
        swell_wave_height_m: at("swell_wave_height", m, mh),
        swell_wave_period_s: at("swell_wave_period", m, mh),
        swell_wave_direction_deg: at("swell_wave_direction", m, mh),
      };
    }),
    marine:
      mcur && wave !== null
        ? {
          wave_m: wave,
          wave_period_s: num(mcur.wave_period),
          wave_direction_deg: num(mcur.wave_direction),
          swell_wave_height_m: num(mcur.swell_wave_height),
          swell_wave_period_s: num(mcur.swell_wave_period),
          swell_wave_direction_deg: num(mcur.swell_wave_direction),
          sea_temp_c: num(mcur.sea_surface_temperature),
        }
        : null,
    tides: tideTurns(seaTimes, seaLevels),
    tide_curve: tideCurve(seaTimes, seaLevels),
    week: scoreWeek(days, weekTides),
  };
}
