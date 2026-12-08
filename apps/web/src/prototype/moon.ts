/**
 * Approximate moon phase and feeding windows (same method as the mobile
 * prototype, apps/mobile/lib/prototype/moon.dart). Display-only helper,
 * not a business rule; Phase 3 moves astronomy to a provider (doc 06).
 */
export const synodicMonthDays = 29.530588853;
const referenceNewMoon = Date.UTC(2000, 0, 6, 18, 14);

export const moonPhases = [
  "newMoon",
  "waxingCrescent",
  "firstQuarter",
  "waxingGibbous",
  "fullMoon",
  "waningGibbous",
  "lastQuarter",
  "waningCrescent",
] as const;
export type MoonPhase = (typeof moonPhases)[number];

export function moonAgeDays(when: Date): number {
  const days = (when.getTime() - referenceNewMoon) / 86_400_000;
  const age = days % synodicMonthDays;
  return age < 0 ? age + synodicMonthDays : age;
}

export function moonIllumination(when: Date): number {
  return (1 - Math.cos((2 * Math.PI * moonAgeDays(when)) / synodicMonthDays)) / 2;
}

export function moonPhase(when: Date): MoonPhase {
  const index =
    Math.floor((moonAgeDays(when) / synodicMonthDays) * 8 + 0.5) % 8;
  return moonPhases[index];
}

export type FeedingWindow = { kind: "major" | "minor"; start: Date; end: Date };

/**
 * Windows for the calendar day that starts at [midnight] (an instant).
 * Major windows centre on moon transit and the opposite transit; minor on
 * approximate moonrise and moonset.
 */
export function feedingWindows(midnight: Date): FeedingWindow[] {
  const noon = new Date(midnight.getTime() + 12 * 3_600_000);
  const age = moonAgeDays(noon);
  const lunarDay = (24 * 60 * synodicMonthDays) / (synodicMonthDays - 1);
  const transit = (12 * 60 + age * (lunarDay - 24 * 60)) % (24 * 60);
  const centres: [FeedingWindow["kind"], number][] = [
    ["major", transit],
    ["major", transit + lunarDay / 2],
    ["minor", transit - lunarDay / 4],
    ["minor", transit + lunarDay / 4],
  ];
  return centres
    .map(([kind, centre]) => {
      const c = ((centre % 1440) + 1440) % 1440;
      const half = kind === "major" ? 60 : 30;
      const start = new Date(midnight.getTime() + Math.round(c - half) * 60_000);
      return { kind, start, end: new Date(start.getTime() + half * 120_000) };
    })
    .sort((a, b) => a.start.getTime() - b.start.getTime());
}
