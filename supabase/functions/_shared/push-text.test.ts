// Unit tests for push text (S13-02). Run with `npm run functions:test`.
import assert from "node:assert/strict";
import { test } from "node:test";

import { pushText } from "./push-text.ts";

const n = (kind: string, extra: Partial<Parameters<typeof pushText>[0]> = {}) =>
  pushText({ kind, count: 1, payload: {}, subject: null, locale: "en", ...extra });

test("every kind has text in all four languages", () => {
  const kinds = ["comment", "like", "follow", "removed", "appeal_upheld", "appeal_overturned",
    "ticket_reply", "tide_window", "gear_due", "event_tomorrow", "advisory"];
  for (const locale of ["ml", "en", "hi", "ar"]) {
    for (const kind of kinds) {
      const t = n(kind, { locale, subject: "X", payload: { start: "06:00", end: "08:00", time: "06:30", count: 1, items: [{ gear: "Reel", task: "Clean" }] } });
      assert.ok(t.title.length > 0 && t.body.length > 0, `${kind} in ${locale}`);
    }
  }
});

test("social pushes name nobody and fold likes", () => {
  assert.equal(n("like").body, "Someone liked your post.");
  assert.equal(n("like", { count: 3 }).body, "3 people liked your post.");
});

test("tide, gear, event and advisory pushes use the reminder details", () => {
  assert.equal(n("tide_window", { payload: { start: "05:15", end: "07:15" } }).body,
    "05:15 to 07:15: the tide turns while wind and swell stay calm.");
  const gear = n("gear_due", { payload: { count: 4, items: [{ gear: "Stradic", task: "Reel cleaning" }, { gear: "Stradic", task: null }] } });
  assert.equal(gear.title, "4 gear tasks need attention");
  assert.equal(gear.body, "Reel cleaning, Line on Stradic …");
  assert.deepEqual(n("event_tomorrow", { subject: "Vypin Anglers", payload: { time: "06:30" } }),
    { title: "Vypin Anglers: event tomorrow", body: "Starts at 06:30." });
  assert.deepEqual(n("advisory", { subject: "Rough sea", payload: { severity: "danger" } }),
    { title: "Safety warning", body: "Rough sea" });
});

test("an unknown language falls back to Malayalam", () => {
  assert.equal(n("follow", { locale: "fr" }).body, "ഒരാൾ നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി.");
});
