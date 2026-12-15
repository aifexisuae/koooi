// "Best days this week" (S14-01): a 0-100 fishing score for each of the next
// seven days, worked out from the forecast get-conditions already fetches.
// Pure and dependency-free so it runs in Deno (Edge Function) and in Node's
// test runner. Reasons are codes with values, never text: the apps word
// them in the reader's language.
//
// Weights: tides 35%, swell 30%, wind 25%, moon 10%. A part with no data
// (inland cells have no sea level or swell; the wave model ends about 9 days
// out) is left out and the others are re-weighted.

export type Rating = "excellent" | "good" | "fair" | "poor";

export type WeekReason =
  | { kind: "swell"; rating: Rating; height_m: number }
  | { kind: "wind"; rating: Rating; kmh: number }
  /** Turns of the modelled tide inside the dawn (05-10) or dusk (16-20) windows. */
  | {
    kind: "tide";
    rating: Rating;
    turns: { time: string; kind: "high" | "low"; window: "dawn" | "dusk" }[];
  }
  /** Nearest main moon phase and how many days from it (negative: before). */
  | { kind: "moon"; rating: Rating; phase: MoonPhaseName | null; days_off: number };

export type MoonPhaseName = "new" | "first_quarter" | "full" | "last_quarter";

export type WeekDay = {
  date: string;
  score: number;
  label: Rating;
  reasons: WeekReason[];
};

export const WEEK_DAYS = 7;

const WEIGHTS = { tide: 0.35, swell: 0.3, wind: 0.25, moon: 0.1 } as const;
const POINTS: Record<Rating, number> = { excellent: 100, good: 70, fair: 40, poor: 10 };

export function swellRating(m: number): Rating {
  return m <= 0.5 ? "excellent" : m <= 1.0 ? "good" : m <= 1.5 ? "fair" : "poor";
}

export function windRating(kmh: number): Rating {
  return kmh <= 15 ? "excellent" : kmh <= 20 ? "good" : kmh <= 30 ? "fair" : "poor";
}

export function labelFor(score: number): Rating {
  return score >= 75 ? "excellent" : score >= 55 ? "good" : score >= 35 ? "fair" : "poor";
}

/** Which prime window a local wall-clock "YYYY-MM-DDTHH:MM" falls in. */
export function primeWindow(time: string): "dawn" | "dusk" | null {
  const hm = time.slice(11, 16);
  if (hm >= "05:00" && hm <= "10:00") return "dawn";
  if (hm >= "16:00" && hm <= "20:00") return "dusk";
  return null;
}

// Mean synodic month and a reference new moon (6 Jan 2000 18:14 UTC). Good to
// about half a day, plenty for a +-2 day bonus.
const SYNODIC = 29.530588853;
const NEW_MOON_REF = Date.UTC(2000, 0, 6, 18, 14);

/** Moon age in days (0 = new) at noon UTC of a "YYYY-MM-DD" date. */
export function moonAge(date: string): number {
  const t = Date.parse(`${date}T12:00:00Z`);
  const days = (t - NEW_MOON_REF) / 86_400_000;
  return ((days % SYNODIC) + SYNODIC) % SYNODIC;
}

export function moonPart(date: string): Extract<WeekReason, { kind: "moon" }> {
  const age = moonAge(date);
  const phases: [MoonPhaseName, number][] = [
    ["new", 0],
    ["first_quarter", SYNODIC / 4],
    ["full", SYNODIC / 2],
    ["last_quarter", (3 * SYNODIC) / 4],
    ["new", SYNODIC],
  ];
  let best: [MoonPhaseName, number] = phases[0];
  for (const p of phases) if (Math.abs(age - p[1]) < Math.abs(age - best[1])) best = p;
  const off = Math.round(age - best[1]);
  const [phase] = best;
  const major = phase === "new" || phase === "full";
  const rating: Rating = major && Math.abs(off) <= 2
    ? "excellent"
    : !major && Math.abs(off) <= 1
    ? "good"
    : "fair";
  return { kind: "moon", rating, phase: rating === "fair" ? null : phase, days_off: off };
}

type DayInput = {
  date: string;
  wind_max_kmh: number | null;
  swell_wave_height_max_m: number | null;
  wave_height_max_m: number | null;
};

/**
 * Scores the first [WEEK_DAYS] days. [tides] are turning points of the
 * modelled sea level over the whole week (null inland, where there is none).
 */
export function scoreWeek(
  days: DayInput[],
  tides: { time: string; kind: "high" | "low" }[] | null,
): WeekDay[] {
  const out: WeekDay[] = [];
  for (const d of days.slice(0, WEEK_DAYS)) {
    const parts: { weight: number; reason: WeekReason }[] = [];
    const swell = d.swell_wave_height_max_m ?? d.wave_height_max_m;
    if (swell !== null) {
      const height_m = Math.round(swell * 10) / 10;
      parts.push({ weight: WEIGHTS.swell, reason: { kind: "swell", rating: swellRating(swell), height_m } });
    }
    if (d.wind_max_kmh !== null) {
      const kmh = Math.round(d.wind_max_kmh);
      parts.push({ weight: WEIGHTS.wind, reason: { kind: "wind", rating: windRating(d.wind_max_kmh), kmh } });
    }
    // A day counts for tides only when the model covers it.
    const dayTides = tides?.filter((t) => t.time.startsWith(d.date)) ?? [];
    if (tides !== null && dayTides.length > 0) {
      const turns = dayTides.flatMap((t) => {
        const window = primeWindow(t.time);
        return window ? [{ time: t.time, kind: t.kind, window }] : [];
      });
      const rating: Rating = turns.length >= 2 ? "excellent" : turns.length === 1 ? "good" : "fair";
      parts.push({ weight: WEIGHTS.tide, reason: { kind: "tide", rating, turns } });
    }
    // The moon alone says nothing about the water: skip days without wind or swell.
    if (parts.length === 0) continue;
    parts.push({ weight: WEIGHTS.moon, reason: moonPart(d.date) });
    const total = parts.reduce((s, p) => s + p.weight, 0);
    const score = Math.round(parts.reduce((s, p) => s + p.weight * POINTS[p.reason.rating], 0) / total);
    out.push({ date: d.date, score, label: labelFor(score), reasons: parts.map((p) => p.reason) });
  }
  return out;
}
