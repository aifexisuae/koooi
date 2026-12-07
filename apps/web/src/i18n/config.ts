export const locales = ["ml", "en", "hi", "ar"] as const;
export type Locale = (typeof locales)[number];

/** Malayalam first (doc 04). */
export const defaultLocale: Locale = "ml";

/** Arabic is right-to-left. */
const rtlLocales: ReadonlySet<Locale> = new Set(["ar"]);

export const localeCookie = "KOOOI_LOCALE";

export function isLocale(value: string | undefined): value is Locale {
  return locales.includes(value as Locale);
}

export function dir(locale: Locale): "rtl" | "ltr" {
  return rtlLocales.has(locale) ? "rtl" : "ltr";
}
