import type { Locale } from "@/i18n/config";
import { regionTimeZone } from "./data";

/** Replaces {name} placeholders in a message. */
export function fill(
  message: string,
  values: Record<string, string | number>,
): string {
  return message.replace(/\{(\w+)\}/g, (_, k: string) =>
    String(values[k] ?? `{${k}}`),
  );
}

/** Western digits in every locale, matching the mobile app. */
const nu = "latn";

export function fmtDate(locale: Locale, iso: string | Date): string {
  return new Intl.DateTimeFormat(locale, {
    month: "short",
    day: "numeric",
    timeZone: regionTimeZone,
    numberingSystem: nu,
  }).format(new Date(iso));
}

export function fmtDateLong(locale: Locale, iso: string | Date): string {
  return new Intl.DateTimeFormat(locale, {
    weekday: "short",
    month: "short",
    day: "numeric",
    year: "numeric",
    timeZone: regionTimeZone,
    numberingSystem: nu,
  }).format(new Date(iso));
}

export function fmtTime(locale: Locale, iso: string | Date): string {
  return new Intl.DateTimeFormat(locale, {
    hour: "numeric",
    minute: "2-digit",
    timeZone: regionTimeZone,
    numberingSystem: nu,
  }).format(new Date(iso));
}

export function fmtNumber(locale: Locale, n: number, digits = 1): string {
  return new Intl.NumberFormat(locale, {
    maximumFractionDigits: digits,
    numberingSystem: nu,
  }).format(n);
}

export function fmtPercent(locale: Locale, f: number): string {
  return new Intl.NumberFormat(locale, {
    style: "percent",
    numberingSystem: nu,
  }).format(f);
}

/** Midnight of [now]'s calendar day in [timeZone], as an instant. */
export function zonedMidnight(now: Date, timeZone: string): Date {
  const parts = Object.fromEntries(
    new Intl.DateTimeFormat("en-US", {
      timeZone,
      hourCycle: "h23",
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit",
      second: "2-digit",
    })
      .formatToParts(now)
      .map((p) => [p.type, p.value]),
  );
  const asUtc = Date.UTC(
    Number(parts.year),
    Number(parts.month) - 1,
    Number(parts.day),
    Number(parts.hour),
    Number(parts.minute),
    Number(parts.second),
  );
  const offset = asUtc - Math.floor(now.getTime() / 1000) * 1000;
  return new Date(
    Date.UTC(Number(parts.year), Number(parts.month) - 1, Number(parts.day)) -
      offset,
  );
}
