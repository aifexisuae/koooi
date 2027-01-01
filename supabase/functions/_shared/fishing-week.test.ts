// Unit tests for the weekly fishing score (S14-01). Run with
// `npm run functions:test` (Node's test runner; also runs under Deno).
import assert from "node:assert/strict";
import { test } from "node:test";

import {
  labelFor,
  moonAge,
  moonPart,
  primeWindow,
  scoreWeek,
  swellRating,
  windRating,
} from "./fishing-week.ts";
import { normaliseConditions } from "./open-meteo.ts";

const day = (date: string, wind: number | null, swell: number | null) => ({
  date,
  wind_max_kmh: wind,
  swell_wave_height_max_m: swell,
  wave_height_max_m: null,
});

test("swell and wind bands follow the brief", () => {
  assert.equal(swellRating(0.5), "excellent");
  assert.equal(swellRating(0.51), "good");
  assert.equal(swellRating(1.0), "good");
  assert.equal(swellRating(1.5), "fair");
  assert.equal(swellRating(1.6), "poor");
  assert.equal(windRating(15), "excellent");
  assert.equal(windRating(20), "good");
  assert.equal(windRating(30), "fair");
  assert.equal(windRating(31), "poor");
  assert.equal(labelFor(75), "excellent");
  assert.equal(labelFor(74), "good");
  assert.equal(labelFor(35), "fair");
  assert.equal(labelFor(34), "poor");
});

test("prime windows are dawn 05-10 and dusk 16-20 local", () => {
  assert.equal(primeWindow("2026-12-15T04:00"), null);
  assert.equal(primeWindow("2026-12-15T05:00"), "dawn");
  assert.equal(primeWindow("2026-12-15T10:00"), "dawn");
  assert.equal(primeWindow("2026-12-15T13:00"), null);
  assert.equal(primeWindow("2026-12-15T18:00"), "dusk");
  assert.equal(primeWindow("2026-12-15T21:00"), null);
});

test("moon phases match known dates", () => {
  // Full moon 24 Dec 2026 01:28 UTC; new moon 9 Dec 2026 00:52 UTC.
  assert.ok(Math.abs(moonAge("2026-12-09")) < 1 || moonAge("2026-12-09") > 28.5);
  const full = moonPart("2026-12-24");
  assert.equal(full.phase, "full");
  assert.equal(full.rating, "excellent");
  assert.equal(moonPart("2026-12-26").phase, "full");
  assert.equal(moonPart("2026-12-26").days_off, 2);
  // First quarter 17 Dec 2026.
  assert.equal(moonPart("2026-12-17").phase, "first_quarter");
  assert.equal(moonPart("2026-12-17").rating, "good");
  // Between phases: no bonus.
  assert.equal(moonPart("2026-12-20").phase, null);
  assert.equal(moonPart("2026-12-20").rating, "fair");
});

test("a calm day with two dawn tide turns scores excellent", () => {
  const [d] = scoreWeek([day("2026-12-24", 10, 0.4)], [
    { time: "2026-12-24T06:00", kind: "low" },
    { time: "2026-12-24T12:00", kind: "high" },
    { time: "2026-12-24T18:00", kind: "low" },
  ]);
  assert.equal(d.label, "excellent");
  assert.equal(d.score, 100);
  assert.deepEqual(d.reasons.map((r) => r.kind), ["swell", "wind", "tide", "moon"]);
  const tide = d.reasons.find((r) => r.kind === "tide");
  assert.ok(tide && tide.kind === "tide");
  assert.deepEqual(tide.turns.map((t) => t.window), ["dawn", "dusk"]);
});

test("rough days score poor and weights follow the brief", () => {
  const [d] = scoreWeek([day("2026-12-20", 40, 2.0)], [{ time: "2026-12-20T13:00", kind: "high" }]);
  // tide fair 40*.35 + swell poor 10*.3 + wind poor 10*.25 + moon fair 40*.1 = 23.5
  assert.equal(d.score, 24);
  assert.equal(d.label, "poor");
});

test("inland days drop tide and swell and re-weight", () => {
  const [d] = scoreWeek([day("2026-12-20", 12, null)], null);
  // wind excellent 100*.25 + moon fair 40*.1, over .35 = 82.9
  assert.equal(d.score, 83);
  assert.deepEqual(d.reasons.map((r) => r.kind), ["wind", "moon"]);
});

test("days without wind or swell are skipped and only 7 are kept", () => {
  const days = Array.from({ length: 10 }, (_, i) => day(`2026-12-${15 + i}`, 10, 0.3));
  days[2] = day("2026-12-17", null, null);
  const week = scoreWeek(days, null);
  assert.equal(week.length, 6);
  assert.ok(!week.some((w) => w.date === "2026-12-17"));
});

test("the conditions payload carries the week", () => {
  const times = Array.from({ length: 48 }, (_, i) => `2026-12-15T${String(i % 24).padStart(2, "0")}:00`)
    .map((t, i) => (i < 24 ? t : t.replace("12-15", "12-16")));
  const levels = times.map((_, i) => Math.sin((i * 2 * Math.PI) / 12.4));
  const payload = normaliseConditions(
    {
      timezone: "Asia/Kolkata",
      current: {},
      daily: { time: ["2026-12-15", "2026-12-16"], wind_speed_10m_max: [12, 25] },
    },
    {
      current: { wave_height: 0.5 },
      hourly: { time: times, sea_level_height_msl: levels },
      daily: { time: ["2026-12-15", "2026-12-16"], swell_wave_height_max: [0.4, 1.2] },
    },
    new Date("2026-12-15T00:00:00Z"),
  );
  assert.equal(payload.week.length, 2);
  assert.equal(payload.week[0].date, "2026-12-15");
  assert.ok(payload.week[0].score > payload.week[1].score);
  assert.ok(payload.week[0].reasons.some((r) => r.kind === "tide"));
});

test("the tide goes as far as the model, not just two days", () => {
  const start = Date.UTC(2026, 11, 26);
  const times = Array.from({ length: 16 * 24 }, (_, i) => new Date(start + i * 3600_000).toISOString().slice(0, 16));
  // The model stops after ten days; the provider pads the rest with nulls.
  const levels = times.map((_, i) => (i < 240 ? Math.sin((i * 2 * Math.PI) / 12.4) : null));
  const payload = normaliseConditions(
    { daily: { time: [] } },
    { hourly: { time: times, sea_level_height_msl: levels } },
    new Date(start),
  );
  assert.equal(payload.tide_curve.length, 240);
  assert.ok(payload.tides.some((t) => t.time.startsWith("2027-01-02")));
});
