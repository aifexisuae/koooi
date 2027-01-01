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

test("wind and waves carry the lowest and highest of several forecasts", () => {
  const time = stamps(48, 60);
  const flat = (v: number | null, n = 48) => time.map((_, i) => (i < n ? v : null));
  const p = normaliseConditions(
    {
      current: { time: "2027-01-01T05:45", wind_speed_10m: 15 },
      hourly: { time, wind_speed_10m: flat(12) },
      daily: { time: ["2027-01-01", "2027-01-02"], wind_speed_10m_max: [16, 17] },
    },
    {
      current: { wave_height: 0.6 },
      hourly: { time, wave_height: flat(0.5) },
      daily: { time: ["2027-01-01", "2027-01-02"], wave_height_max: [0.6, 0.6] },
    },
    new Date(START),
    {
      wind: { hourly: { time, wind_speed_10m_icon_seamless: flat(20), wind_speed_10m_gfs_seamless: flat(10, 30) } },
      // All zeros is a land cell, not a calm sea.
      wave: { hourly: { time, wave_height_ecmwf_wam025: flat(1.8), wave_height_ncep_gfswave025: flat(0) } },
    },
  );
  assert.deepEqual([p.current.wind_kmh, p.current.wind_low_kmh, p.current.wind_high_kmh], [15, 10, 20]);
  assert.deepEqual([p.marine?.wave_m, p.marine?.wave_low_m, p.marine?.wave_high_m], [0.6, 0.6, 1.8]);
  assert.deepEqual([p.hourly[40].wind_low_kmh, p.hourly[40].wind_high_kmh], [12, 20]);
  assert.deepEqual([p.hourly[3].wave_low_m, p.hourly[3].wave_high_m], [0.5, 1.8]);
  assert.deepEqual([p.daily[0].wind_max_low_kmh, p.daily[0].wind_max_high_kmh], [10, 20]);
  // The second day has only 6 hours of one forecast, which can't lower it.
  assert.deepEqual([p.daily[1].wind_max_low_kmh, p.daily[1].wind_max_high_kmh], [17, 20]);
  assert.equal(p.daily[1].wave_height_max_high_m, 1.8);

  const short = normaliseConditions(
    { daily: { time: ["2027-01-02"], wind_speed_10m_max: [17] }, hourly: { time, wind_speed_10m: flat(12) } },
    null,
    new Date(START),
    { wind: { hourly: { time, wind_speed_10m_icon_seamless: flat(25, 30) } }, wave: null },
  );
  // A forecast that ends partway still raises the day to its highest hour.
  assert.deepEqual([short.daily[0].wind_max_low_kmh, short.daily[0].wind_max_high_kmh], [17, 25]);
});

test("without the other forecasts the range is the default value", () => {
  const time = stamps(24, 60);
  const p = normaliseConditions(
    { current: { wind_speed_10m: 9 }, hourly: { time, wind_speed_10m: time.map(() => 9) } },
    null,
    new Date(START),
    { wind: null, wave: { hourly: { time, wave_height_ecmwf_wam: time.map(() => 1) } } },
  );
  assert.deepEqual([p.current.wind_low_kmh, p.current.wind_high_kmh], [9, 9]);
  assert.equal(p.marine, null);
  assert.equal(p.hourly[0].wave_high_m, null);
});
