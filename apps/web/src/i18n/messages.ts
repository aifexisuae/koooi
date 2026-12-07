import { locale as localeParam } from "next/root-params";
import { notFound } from "next/navigation";

import { isLocale, type Locale } from "./config";
import type en from "./messages/en.json";

export type Messages = typeof en;

const loaders: Record<Locale, () => Promise<Messages>> = {
  ml: () => import("./messages/ml.json").then((m) => m.default),
  en: () => import("./messages/en.json").then((m) => m.default),
  hi: () => import("./messages/hi.json").then((m) => m.default),
  ar: () => import("./messages/ar.json").then((m) => m.default),
};

/** Current locale from the URL; 404 for anything unsupported. */
export async function getLocale(): Promise<Locale> {
  const value = await localeParam();
  if (!isLocale(value)) notFound();
  return value;
}

export async function getMessages(): Promise<Messages> {
  return loaders[await getLocale()]();
}
