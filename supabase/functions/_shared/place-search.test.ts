import assert from "node:assert/strict";
import { test } from "node:test";

import { parsePlaces, searchText, searchUrl } from "./place-search.ts";

const row = (over: Record<string, unknown> = {}) => ({
  name: "Lisbon", latitude: 38.71667, longitude: -9.13333, feature_code: "PPLC",
  country_code: "PT", country: "Portugal", admin1: "Lisbon", ...over,
});

test("search text is trimmed and bounded", () => {
  assert.equal(searchText("  new   york "), "new york");
  assert.equal(searchText("دبي"), "دبي");
  assert.equal(searchText("a"), null);
  assert.equal(searchText("x".repeat(81)), null);
  assert.equal(searchText(42), null);
});

test("the text is escaped and the language falls back to English", () => {
  const url = new URL(searchUrl("são paulo&count=99", "xx"));
  assert.equal(url.searchParams.get("name"), "são paulo&count=99");
  assert.equal(url.searchParams.get("count"), "10");
  assert.equal(url.searchParams.get("language"), "en");
  assert.equal(new URL(searchUrl("दिल्ली", "hi")).searchParams.get("language"), "hi");
});

test("places keep town-level positions anywhere in the world", () => {
  assert.deepEqual(parsePlaces({
    results: [row(), row({ name: "Auckland", latitude: -36.84853, longitude: 174.76349, country_code: "nz", country: "New Zealand", admin1: "Auckland" })],
  }), [
    { name: "Lisbon", area: "Lisbon", country: "Portugal", country_code: "PT", lat: 38.7, lng: -9.1 },
    { name: "Auckland", area: "Auckland", country: "New Zealand", country_code: "NZ", lat: -36.8, lng: 174.8 },
  ]);
});

test("airports, broken rows and look-alikes are left out", () => {
  assert.equal(parsePlaces({
    results: [
      row(), row({ feature_code: "ADM1" }), row({ name: "Lisbon Airport", feature_code: "AIRP" }),
      row({ name: "A", country_code: undefined }), row({ name: "B", latitude: null }),
    ],
  }).length, 1);
});

test("same name in another area stays", () => {
  assert.equal(parsePlaces({
    results: [row({ name: "Springfield", admin1: "Illinois" }), row({ name: "Springfield", admin1: "Missouri" })],
  }).length, 2);
});

test("no matches gives an empty list", () => {
  assert.deepEqual(parsePlaces({ generationtime_ms: 0.5 }), []);
  assert.deepEqual(parsePlaces(null), []);
});
