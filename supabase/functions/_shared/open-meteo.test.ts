import assert from "node:assert/strict";
import { test } from "node:test";

import { normaliseConditions, tideTurns } from "./open-meteo.ts";

const START = Date.UTC(2027, 0, 1);
const stamps = (n: number, minutes: number) =>
  Array.from({ length: n }, (_, i) => new Date(START + i * minutes * 60_000).toISOString().slice(0, 16));
// A 12-hour tide, high at 01:20, 13:20 and so on, in whole centimetres.
const level = (minute: number) => Math.round(Math.cos(((minute - 80) * 2 * Math.PI) / 720) * 50) / 100;
const series = (n: number, minutes: number) => Array.from({ length: n }, (_, i) => level(i * minutes));

const marine = {
  hourly: { time: stamps(48, 60), sea_level_height_msl: series(48, 60) },
  minutely_15: { time: stamps(192, 15), sea_level_height_msl: series(192, 15) },
};

test("tide times come from the 15-minute levels", () => {
  const p = normaliseConditions({ utc_offset_seconds: 14400 }, marine, new Date(START));
  assert.equal(p.utc_offset_seconds, 14400);
  assert.deepEqual(p.tides.map((t) => t.kind), ["high", "low", "high", "low", "high", "low", "high", "low"]);
  p.tides.forEach((t, i) => {
    const real = START + (80 + i * 360) * 60_000;
    assert.ok(Math.abs(Date.parse(`${t.time}Z`) - real) <= 15 * 60_000, t.time);
  });
  assert.equal(p.tide_curve.length, 48);
});

test("without 15-minute levels the hourly ones are used", () => {
  const p = normaliseConditions({}, { hourly: marine.hourly }, new Date(START));
  assert.equal(p.utc_offset_seconds, null);
  assert.equal(p.tides[1].time.slice(14), "00");
  assert.equal(p.tides.length, 8);
});

test("a flat top is one turn, timed at its middle", () => {
  const t = tideTurns(stamps(7, 60), [0, 0.1, 0.2, 0.2, 0.2, 0.1, 0]);
  assert.deepEqual(t, [{ time: "2027-01-01T03:00", kind: "high", height_m: 0.2 }]);
});

test("a pause or ripple while the tide rises is not a turn", () => {
  const t = tideTurns(stamps(9, 60), [0.1, 0, 0.1, 0.1, 0.2, 0.18, 0.3, 0.4, 0.3]);
  assert.deepEqual(t.map((x) => [x.kind, x.height_m]), [["low", 0], ["high", 0.4]]);
});

test("a gap in the model is not bridged, and no data gives no turns", () => {
  assert.deepEqual(tideTurns(stamps(5, 60), [0, 0.3, null, 0.1, 0]), []);
  assert.deepEqual(tideTurns([], []), []);
});

test("a day when the sun does not rise or set has no times", () => {
  const p = normaliseConditions({
    daily: {
      time: ["2027-01-01", "2027-07-01", "2027-03-01"],
      sunrise: ["2027-01-01T00:00", "2027-07-01T00:00", "2027-03-01T06:58"],
      sunset: ["2027-01-01T00:00", "2027-07-02T00:00", "2027-03-01T16:55"],
    },
  }, null, new Date(START));
  assert.deepEqual(p.daily.map((d) => [d.sunrise, d.sunset]), [
    ["", ""],
    ["", ""],
    ["2027-03-01T06:58", "2027-03-01T16:55"],
  ]);
});
