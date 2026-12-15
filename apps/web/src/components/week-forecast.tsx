"use client";

import { useState } from "react";

import type { WeekDay, WeekRating, WeekReason } from "@koooi/contracts";
import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import { fill, fmtNumber } from "@/prototype/format";

import { Icon } from "./brand";

type T = Messages["week"];

// Times and dates in the forecast are local wall-clock values without an
// offset: read them as UTC and format them in UTC so they never shift.
const asUtc = (s: string) => new Date(s.length === 10 ? `${s}T00:00:00Z` : `${s}:00Z`);
const fmt = (locale: Locale, s: string, o: Intl.DateTimeFormatOptions) =>
  new Intl.DateTimeFormat(locale, { ...o, timeZone: "UTC", numberingSystem: "latn" }).format(asUtc(s));

/** Green, amber, grey and red for excellent, good, fair and poor. */
const tone: Record<WeekRating, string> = {
  excellent: "text-success",
  good: "text-sun-400",
  fair: "text-muted",
  poor: "text-danger",
};

/** One line per reason in the reader's language. */
export function reasonLines(locale: Locale, t: T, reasons: WeekReason[]): string[] {
  return reasons.flatMap((r): string[] => {
    switch (r.kind) {
      case "swell":
        return [`${t.swell[r.rating]} ${fmtNumber(locale, r.height_m)} m`];
      case "wind":
        return [`${t.wind[r.rating]} ${fmtNumber(locale, r.kmh, 0)} km/h`];
      case "tide":
        return r.turns.length === 0
          ? [t.noPrimeTide]
          : r.turns.map((x) => `${t.tideTurn[x.window]} ${fmt(locale, x.time, { hour: "numeric", minute: "2-digit" })}`);
      case "moon": {
        if (r.phase === null) return [t.moon.none];
        const days = Math.abs(r.days_off);
        const away = days === 0 ? t.today : days === 1 ? t.oneDayAway : fill(t.daysAway, { days });
        return [`${t.moon[r.phase]}, ${away}`];
      }
    }
  });
}

/** Seven compact day cards; tap one to see why it scored as it did. */
export function WeekForecast({ week, locale, t }: { week: WeekDay[]; locale: Locale; t: T }) {
  const [open, setOpen] = useState<number | null>(null);
  const day = open === null ? null : week[open];
  return (
    <section aria-labelledby="week-title" className="flex flex-col gap-3">
      <h2 id="week-title" className="text-xl font-bold">
        {t.title}
      </h2>
      <ul className="flex gap-2 overflow-x-auto pb-1">
        {week.map((d, i) => {
          const name = i === 0 ? t.todayLabel : fmt(locale, d.date, { weekday: "short" });
          return (
            <li key={d.date} className="shrink-0">
              <button
                type="button"
                aria-expanded={open === i}
                aria-controls="week-reasons"
                aria-label={`${name}: ${t.rating[d.label]}`}
                onClick={() => setOpen(open === i ? null : i)}
                className={`flex min-h-24 w-24 flex-col items-center justify-center gap-1 rounded-card p-2 shadow-soft ${
                  open === i ? "bg-blue-100 ring-2 ring-primary" : "bg-white"
                }`}
              >
                <span className="font-bold">{name}</span>
                <Icon name="hook" className={`size-7 ${tone[d.label]}`} />
                <span className="text-sm">{t.rating[d.label]}</span>
              </button>
            </li>
          );
        })}
      </ul>
      {day && (
        <div id="week-reasons" className="rounded-card bg-white p-5 shadow-soft">
          <p className="font-bold">
            {fmt(locale, day.date, { weekday: "long", month: "short", day: "numeric" })} · {t.rating[day.label]}
          </p>
          <ul className="mt-2 list-disc ps-5">
            {reasonLines(locale, t, day.reasons).map((line) => (
              <li key={line}>{line}</li>
            ))}
          </ul>
          <p className="mt-2 text-xs text-muted">{t.explain}</p>
        </div>
      )}
    </section>
  );
}
