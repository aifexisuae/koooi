// Open-Meteo client (https://open-meteo.com, data CC BY 4.0; the free API is
// for non-commercial use, so a paid plan or another provider is needed
// before launch). Returns one normalised payload so the provider can be
// swapped without changing the apps.

import { scoreWeek, type WeekDay } from "./fishing-week.ts";

export type Conditions = {
  source: "open-meteo";
  attribution: string;
  fetched_at: string;
  timezone: string;
  // The place's offset from UTC now: every wall-clock time here is in it.
  utc_offset_seconds: number | null;
  current: {
    temp_c: number | null;
    wind_kmh: number | null;
    // Lowest and highest of several forecasts for this hour, the value above
    // included. Equal when only one forecast answered.
    wind_low_kmh: number | null;
    wind_high_kmh: number | null;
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
    // Lowest and highest of the forecasts' own daily maximums.
    wind_max_low_kmh: number | null;
    wind_max_high_kmh: number | null;
    wind_dir_deg: number | null;
    weather_code: number | null;
    wave_height_max_m: number | null;
    wave_height_max_low_m: number | null;
    wave_height_max_high_m: number | null;
    wave_period_max_s: number | null;
    wave_direction_deg: number | null;
    swell_wave_height_max_m: number | null;
    swell_wave_period_max_s: number | null;
    swell_wave_direction_deg: number | null;
  }[];
  marine: {
    wave_m: number | null;
    wave_low_m: number | null;
    wave_high_m: number | null;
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
  wind_low_kmh: number | null;
  wind_high_kmh: number | null;
  wind_dir_deg: number | null;
  rain_chance_pct: number | null;
  weather_code: number | null;
  wave_height_m: number | null;
  wave_low_m: number | null;
  wave_high_m: number | null;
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

/// Smallest rise or fall that counts as a tide, in metres.
const TIDE_STEP_M = 0.05;

// High and low water from a sea level series, highs and lows alternating: a
// turn counts once the water has moved 5 cm back from it, so ripples and
// short pauses on the way up or down are not turns. The model's levels are
// whole centimetres, so the top of a tide is often several equal readings:
// the middle one is the time given.
export function tideTurns(times: unknown[], levels: unknown[]): Tide[] {
  const out: Tide[] = [];
  type Peak = { from: number; to: number; level: number };
  let high: Peak | null = null;
  let low: Peak | null = null;
  let start = 0;
  // Which turn is being looked for; null until the first 5 cm of movement.
  let seeking: "high" | "low" | null = null;
  const add = (kind: "high" | "low", p: Peak) => {
    // Water already turning at the first reading: its real turn was earlier.
    if (p.from === start) return;
    const mid = Math.floor((p.from + p.to) / 2);
    out.push({ time: String(times[mid]), kind, height_m: Math.round(p.level * 100) / 100 });
  };
  for (let i = 0; i < levels.length; i++) {
    const h = num(levels[i]);
    if (h === null) {
      // A gap in the model: start again after it.
      high = low = seeking = null;
      continue;
    }
    const here: Peak = { from: i, to: i, level: h };
    if (high === null || low === null) {
      start = i;
      high = here;
      low = { ...here };
      continue;
    }
    if (h > high.level) high = here;
    else if (h === high.level && high.to === i - 1) high.to = i;
    if (h < low.level) low = { ...here };
    else if (h === low.level && low.to === i - 1) low.to = i;
    if (seeking !== "low" && high.level - h >= TIDE_STEP_M) {
      add("high", high);
      seeking = "low";
      low = { ...here };
    } else if (seeking !== "high" && h - low.level >= TIDE_STEP_M) {
      add("low", low);
      seeking = "high";
      high = { ...here };
    }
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

// Forecasts compared with the provider's default one. A single model can be
// far from the others near a coast, which matters for safety at sea.
const WIND_MODELS = ["icon_seamless", "ecmwf_ifs", "gfs_seamless"];
const WAVE_MODELS = ["ecmwf_wam", "ecmwf_wam025", "ncep_gfswave016", "ncep_gfswave025"];

/** Each model's series of [field]. A model that sent nothing but nulls or
 * zeros has no data here (a land cell), not a flat calm, and is left out. */
function modelSeries(raw: Json | null, field: string, models: string[]): Map<string, number>[] {
  const hourly = (raw?.hourly ?? {}) as Json;
  const times = arr(hourly.time);
  return models.map((m) => arr(hourly[`${field}_${m}`]).map(num))
    .filter((values) => values.some((v) => v !== null && v !== 0))
    .map((values) => {
      const at = new Map<string, number>();
      values.forEach((v, i) => v !== null && at.set(String(times[i]), v));
      return at;
    });
}

type Range = { low: number | null; high: number | null };

/** Lowest and highest of the known values. */
function range(values: (number | null | undefined)[]): Range {
  const known = values.filter((v): v is number => typeof v === "number");
  return known.length === 0
    ? { low: null, high: null }
    : { low: Math.min(...known), high: Math.max(...known) };
}

/** Lowest and highest of the models' own maximums on [date], with the
 * default's [value] included. A model that ends partway through the day can
 * raise the high, so a day is never below one of its hours, but its maximum
 * is not a day's maximum and does not lower the low. */
function dayRange(series: Map<string, number>[], date: string, value: number | null): Range {
  if (value === null) return { low: null, high: null };
  let low = value;
  let high = value;
  for (const s of series) {
    const day: number[] = [];
    for (const [t, v] of s) if (t.startsWith(date)) day.push(v);
    if (day.length === 0) continue;
    const top = Math.max(...day);
    high = Math.max(high, top);
    if (day.length >= 18) low = Math.min(low, top);
  }
  return { low, high };
}

export async function fetchConditions(lat: number, lng: number, timeoutMs = 6000): Promise<Conditions> {
  const at = `latitude=${lat}&longitude=${lng}&timezone=auto&forecast_days=${FORECAST_DAYS}`;
  // Extra forecasts only widen the range: without them the default still shows.
  const windModels = getJson(
    `https://api.open-meteo.com/v1/forecast?${at}&hourly=wind_speed_10m&models=${WIND_MODELS.join(",")}`,
    timeoutMs,
  ).catch(() => null);
  const waveModels = getJson(
    `https://marine-api.open-meteo.com/v1/marine?${at}&hourly=wave_height&models=${WAVE_MODELS.join(",")}`,
    timeoutMs,
  ).catch(() => null);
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
      // Every 15 minutes, for the times of high and low water.
      "&minutely_15=sea_level_height_msl" +
      "&daily=wave_height_max,wave_period_max,wave_direction_dominant" +
      ",swell_wave_height_max,swell_wave_period_max,swell_wave_direction_dominant",
    timeoutMs,
  ).catch(() => null);
  return normaliseConditions(forecast, marine, new Date(), {
    wind: await windModels,
    wave: await waveModels,
  });
}

/** The provider's responses as one payload. Pure, for tests. */
export function normaliseConditions(
  forecast: Json,
  marine: Json | null,
  now: Date,
  models: { wind: Json | null; wave: Json | null } = { wind: null, wave: null },
): Conditions {
  const winds = modelSeries(models.wind, "wind_speed_10m", WIND_MODELS);
  // No default wave reading means no sea here; the others can't say otherwise.
  const waves = marine ? modelSeries(models.wave, "wave_height", WAVE_MODELS) : [];
  const windRange = (t: string, v: number | null) => range(v === null ? [] : [v, ...winds.map((s) => s.get(t))]);
  const waveRange = (t: string, v: number | null) => range(v === null ? [] : [v, ...waves.map((s) => s.get(t))]);
  const cur = (forecast.current ?? {}) as Json;
  const daily = (forecast.daily ?? {}) as Json;
  const fh = (forecast.hourly ?? {}) as Json;
  const mcur = (marine?.current ?? null) as Json | null;
  const wave = mcur ? num(mcur.wave_height) : null;
  // The hour that holds the current readings.
  const thisHour = `${String(cur.time ?? "").slice(0, 13)}:00`;
  const windNow = windRange(thisHour, num(cur.wind_speed_10m));
  const waveNow = waveRange(thisHour, wave);
  const mh = (marine?.hourly ?? {}) as Json;
  const md = (marine?.daily ?? {}) as Json;
  // Marine rows by time, so the two series line up even if one is shorter.
  const mAt = new Map(arr(mh.time).map((t, i) => [String(t), i]));
  const mDay = new Map(arr(md.time).map((t, i) => [String(t), i]));
  const at = (key: string, i: number | undefined, src: Json) => (i === undefined ? null : num(arr(src[key])[i]));
  const seaTimes = arr(mh.time).slice(0, TIDE_HOURS);
  const seaLevels = arr(mh.sea_level_height_msl).slice(0, TIDE_HOURS);
  // Turns from the 15-minute levels; from the hourly ones if those are missing.
  const fine = (marine?.minutely_15 ?? {}) as Json;
  const fineLevels = arr(fine.sea_level_height_msl).slice(0, TIDE_HOURS * 4);
  const tides = fineLevels.some((v) => num(v) !== null)
    ? tideTurns(arr(fine.time), fineLevels)
    : tideTurns(seaTimes, seaLevels);
  const hasTide = seaLevels.some((v) => num(v) !== null);
  const days = arr(daily.time).map((d, i) => {
    const m = mDay.get(String(d));
    // On polar days and nights the provider sends 00:00 for both. Sent on as
    // empty, so the apps don't show midnight as sunrise and sunset.
    const rise = String(arr(daily.sunrise)[i] ?? "");
    const set = String(arr(daily.sunset)[i] ?? "");
    const noSun = rise.slice(11) === set.slice(11);
    const windMax = num(arr(daily.wind_speed_10m_max)[i]);
    const waveMax = at("wave_height_max", m, md);
    const windDay = dayRange(winds, String(d), windMax);
    const waveDay = dayRange(waves, String(d), waveMax);
    return {
      date: String(d),
      sunrise: noSun ? "" : rise,
      sunset: noSun ? "" : set,
      rain_chance_pct: num(arr(daily.precipitation_probability_max)[i]),
      temp_max_c: num(arr(daily.temperature_2m_max)[i]),
      temp_min_c: num(arr(daily.temperature_2m_min)[i]),
      wind_max_kmh: windMax,
      wind_max_low_kmh: windDay.low,
      wind_max_high_kmh: windDay.high,
      wind_dir_deg: num(arr(daily.wind_direction_10m_dominant)[i]),
      weather_code: num(arr(daily.weather_code)[i]),
      wave_height_max_m: waveMax,
      wave_height_max_low_m: waveDay.low,
      wave_height_max_high_m: waveDay.high,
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
    utc_offset_seconds: num(forecast.utc_offset_seconds),
    current: {
      temp_c: num(cur.temperature_2m),
      wind_kmh: num(cur.wind_speed_10m),
      wind_low_kmh: windNow.low,
      wind_high_kmh: windNow.high,
      wind_dir_deg: num(cur.wind_direction_10m),
      precip_mm: num(cur.precipitation),
      cloud_pct: num(cur.cloud_cover),
      weather_code: num(cur.weather_code),
    },
    daily: days,
    hourly: arr(fh.time).map((t, i) => {
      const m = mAt.get(String(t));
      const windValue = num(arr(fh.wind_speed_10m)[i]);
      const waveValue = at("wave_height", m, mh);
      const wind = windRange(String(t), windValue);
      const waveHour = waveRange(String(t), waveValue);
      return {
        time: String(t),
        temp_c: num(arr(fh.temperature_2m)[i]),
        wind_kmh: windValue,
        wind_low_kmh: wind.low,
        wind_high_kmh: wind.high,
        wind_dir_deg: num(arr(fh.wind_direction_10m)[i]),
        rain_chance_pct: num(arr(fh.precipitation_probability)[i]),
        weather_code: num(arr(fh.weather_code)[i]),
        wave_height_m: waveValue,
        wave_low_m: waveHour.low,
        wave_high_m: waveHour.high,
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
          wave_low_m: waveNow.low,
          wave_high_m: waveNow.high,
          wave_period_s: num(mcur.wave_period),
          wave_direction_deg: num(mcur.wave_direction),
          swell_wave_height_m: num(mcur.swell_wave_height),
          swell_wave_period_s: num(mcur.swell_wave_period),
          swell_wave_direction_deg: num(mcur.swell_wave_direction),
          sea_temp_c: num(mcur.sea_surface_temperature),
        }
        : null,
    tides,
    tide_curve: tideCurve(seaTimes, seaLevels),
    week: scoreWeek(days, hasTide ? tides : null),
  };
}
