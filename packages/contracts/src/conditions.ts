// The get-conditions Edge Function's response (FR-04). Mirrors
// supabase/functions/_shared/open-meteo.ts, which Deno cannot import from
// here; change both together. Times are local wall-clock times without an
// offset. Every reading can be null: inland cells have no marine data, and
// the wave model ends before the 16-day weather forecast does.

export type ConditionsCurrent = {
  temp_c: number | null;
  wind_kmh: number | null;
  /** Lowest and highest of several forecasts. Missing on older payloads. */
  wind_low_kmh?: number | null;
  wind_high_kmh?: number | null;
  wind_dir_deg: number | null;
  precip_mm: number | null;
  cloud_pct: number | null;
  weather_code: number | null;
};

/** Combined sea (wind waves plus swell) and the swell on its own. */
export type SwellData = {
  wave_height_m: number | null;
  /** Lowest and highest of several forecasts. Missing on older payloads. */
  wave_low_m?: number | null;
  wave_high_m?: number | null;
  wave_period_s: number | null;
  wave_direction_deg: number | null;
  swell_wave_height_m: number | null;
  swell_wave_period_s: number | null;
  swell_wave_direction_deg: number | null;
};

export type ConditionsMarine = {
  wave_m: number | null;
  /** Lowest and highest of several forecasts. Missing on older payloads. */
  wave_low_m?: number | null;
  wave_high_m?: number | null;
  wave_period_s: number | null;
  wave_direction_deg: number | null;
  swell_wave_height_m: number | null;
  swell_wave_period_s: number | null;
  swell_wave_direction_deg: number | null;
  sea_temp_c: number | null;
};

export type ConditionsDay = {
  date: string;
  /** Empty, with sunset, on a day the sun does not rise or set. */
  sunrise: string;
  sunset: string;
  rain_chance_pct: number | null;
  temp_max_c: number | null;
  temp_min_c: number | null;
  wind_max_kmh: number | null;
  /** Lowest and highest of several forecasts. Missing on older payloads. */
  wind_max_low_kmh?: number | null;
  wind_max_high_kmh?: number | null;
  wind_dir_deg: number | null;
  weather_code: number | null;
  /** Day's highest combined sea and swell, and dominant directions. */
  wave_height_max_m: number | null;
  /** Lowest and highest of several forecasts. Missing on older payloads. */
  wave_height_max_low_m?: number | null;
  wave_height_max_high_m?: number | null;
  wave_period_max_s: number | null;
  wave_direction_deg: number | null;
  swell_wave_height_max_m: number | null;
  swell_wave_period_max_s: number | null;
  swell_wave_direction_deg: number | null;
};

export type ConditionsHour = SwellData & {
  time: string;
  temp_c: number | null;
  wind_kmh: number | null;
  /** Lowest and highest of several forecasts. Missing on older payloads. */
  wind_low_kmh?: number | null;
  wind_high_kmh?: number | null;
  wind_dir_deg: number | null;
  rain_chance_pct: number | null;
  weather_code: number | null;
};

export type ConditionsTide = { time: string; kind: "high" | "low"; height_m: number };

export type ConditionsResponse = {
  source: "open-meteo";
  attribution: string;
  fetched_at: string;
  timezone: string;
  /** The place's offset from UTC. Missing on payloads cached before it. */
  utc_offset_seconds?: number | null;
  current: ConditionsCurrent;
  /** Today and the next 15 days. */
  daily: ConditionsDay[];
  /** Every hour of the 16 days, from midnight today. */
  hourly: ConditionsHour[];
  marine: ConditionsMarine | null;
  /** Modelled, not an official tide table: as far as the model goes (about 10 days). */
  tides: ConditionsTide[];
  tide_curve: { time: string; height_m: number }[];
  /** "Best days this week" (S14-01). Missing on payloads cached before it. */
  week?: WeekDay[];
};

/** Mirrors supabase/functions/_shared/fishing-week.ts. */
export type WeekRating = "excellent" | "good" | "fair" | "poor";
export type MoonPhaseName = "new" | "first_quarter" | "full" | "last_quarter";

export type WeekReason =
  | { kind: "swell"; rating: WeekRating; height_m: number }
  | { kind: "wind"; rating: WeekRating; kmh: number }
  | {
    kind: "tide";
    rating: WeekRating;
    turns: { time: string; kind: "high" | "low"; window: "dawn" | "dusk" }[];
  }
  | { kind: "moon"; rating: WeekRating; phase: MoonPhaseName | null; days_off: number };

export type WeekDay = {
  date: string;
  /** 0 to 100: tides 35%, swell 30%, wind 25%, moon 10%. */
  score: number;
  label: WeekRating;
  reasons: WeekReason[];
};

/** Days of forecast the function returns. */
export const FORECAST_DAYS = 16;
