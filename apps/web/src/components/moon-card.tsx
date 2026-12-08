"use client";

import { useEffect, useState } from "react";

import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import { regionTimeZone } from "@/prototype/data";
import {
  fill,
  fmtPercent,
  fmtTime,
  zonedMidnight,
} from "@/prototype/format";
import {
  feedingWindows,
  moonIllumination,
  moonPhase,
  type FeedingWindow,
  type MoonPhase,
} from "@/prototype/moon";

import { IconTile } from "./brand";

type State = { phase: MoonPhase; lit: number; windows: FeedingWindow[] };

/**
 * Today's moon phase and feeding windows in the region's time zone.
 * Computed after mount: the current time is never baked into the
 * prerendered page.
 */
export function MoonCard({
  locale,
  t,
}: {
  locale: Locale;
  t: Pick<Messages, "today" | "moon">;
}) {
  const [state, setState] = useState<State | null>(null);

  useEffect(() => {
    const now = new Date();
    const midnight = zonedMidnight(now, regionTimeZone);
    // eslint-disable-next-line react-hooks/set-state-in-effect -- time is read once after mount
    setState({
      phase: moonPhase(now),
      lit: moonIllumination(now),
      windows: feedingWindows(midnight),
    });
  }, []);

  return (
    <section
      aria-labelledby="moon-title"
      className="rounded-card bg-white p-5 shadow-soft"
    >
      <h2 id="moon-title" className="flex items-center gap-3 text-lg font-bold">
        <IconTile name="moon" tone="blue" />
        {t.today.moonTitle}
      </h2>
      {state === null ? (
        <p className="mt-2 text-muted" aria-live="polite">
          {t.today.loading}
        </p>
      ) : (
        <>
          <p className="mt-2">
            {t.moon[state.phase]} ·{" "}
            {fill(t.today.lit, { percent: fmtPercent(locale, state.lit) })}
          </p>
          <ul className="mt-3 flex flex-col gap-2">
            {state.windows.map((w) => (
              <li key={w.start.toISOString()} className="flex items-center gap-3">
                <span
                  className={`inline-block w-20 rounded-full py-1 text-center text-sm ${
                    w.kind === "major" ? "bg-blue-100" : "bg-aqua-100"
                  }`}
                >
                  {w.kind === "major" ? t.today.major : t.today.minor}
                </span>
                <span dir="ltr">
                  {fmtTime(locale, w.start)} – {fmtTime(locale, w.end)}
                </span>
              </li>
            ))}
          </ul>
        </>
      )}
      <p className="mt-3 text-xs text-muted">{t.today.approximate}</p>
    </section>
  );
}
