// Unit tests for tomorrow's fishing window (S13-03). Run with
// `npm run functions:test`.
import assert from "node:assert/strict";
import { test } from "node:test";

import { fishingWindow, tomorrowIn } from "./tide-window.ts";

const day = "2027-01-02";
const hours = (wind: number | null, swell: number | null) =>
  Array.from({ length: 24 }, (_, h) => ({
    time: `${day}T${String(h).padStart(2, "0")}:00`,
    wind_kmh: wind,
    swell_wave_height_m: swell,
  }));

test("a calm turn in daylight gives an hour either side", () => {
  const w = fishingWindow(hours(10, 0.8), [{ time: `${day}T06:15`, kind: "low" }], day);
  assert.deepEqual(w, { start: "05:15", end: "07:15" });
});

test("turns at night or on another day are skipped", () => {
  const tides = [
    { time: "2027-01-01T08:00", kind: "high" as const },
    { time: `${day}T02:30`, kind: "high" as const },
    { time: `${day}T21:00`, kind: "low" as const },
  ];
  assert.equal(fishingWindow(hours(10, 0.8), tides, day), null);
});

test("wind of 20 km/h or more, or swell of 1.5 m or more, rules a turn out", () => {
  const tide = [{ time: `${day}T10:00`, kind: "high" as const }];
  assert.equal(fishingWindow(hours(20, 0.5), tide, day), null);
  assert.equal(fishingWindow(hours(8, 1.5), tide, day), null);
  const rough = hours(8, 0.5);
  rough[11] = { ...rough[11], wind_kmh: 25 };
  assert.equal(fishingWindow(rough, tide, day), null, "the hour after counts too");
});

test("inland places (no swell data) never get a window", () => {
  assert.equal(fishingWindow(hours(5, null), [{ time: `${day}T09:00`, kind: "low" }], day), null);
});

test("the first calm turn wins", () => {
  const h = hours(8, 0.5);
  h[7] = { ...h[7], swell_wave_height_m: 2 };
  const tides = [
    { time: `${day}T07:00`, kind: "low" as const },
    { time: `${day}T13:00`, kind: "high" as const },
  ];
  assert.deepEqual(fishingWindow(h, tides, day), { start: "12:00", end: "14:00" });
});

test("tomorrow is worked out in the place's own time zone", () => {
  const now = new Date("2027-01-01T20:30:00Z");
  assert.equal(tomorrowIn("Asia/Kolkata", now), "2027-01-03");
  assert.equal(tomorrowIn("Asia/Dubai", now), "2027-01-03");
  assert.equal(tomorrowIn("UTC", now), "2027-01-02");
});
