"use server";

import { redirect } from "next/navigation";

import { isLocale, type Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;

function localeFrom(form: FormData): Locale {
  const l = String(form.get("locale") ?? "");
  return isLocale(l) ? l : "ml";
}

async function start(form: FormData) {
  const locale = localeFrom(form);
  const event = String(form.get("event") ?? "");
  if (!authEnabled || !UUID.test(event)) redirect(`/${locale}/community`);
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims?.sub) redirect(`/${locale}/sign-in`);
  return { locale, event, supabase, back: `/${locale}/events/${event}` };
}

/** Error codes from the database, as words the page can explain. */
function reason(code: string | undefined): string {
  switch (code) {
    case "42501":
      return "register";
    case "23514":
      return "eligible";
    case "54000":
      return "limit";
    case "23505":
      return "already";
    case "55000":
    case "P0002":
      return "closed";
    default:
      return "failed";
  }
}

export async function registerForEvent(form: FormData): Promise<void> {
  const { event, supabase, back } = await start(form);
  const { error } = await supabase.rpc("register_event", { p_event: event });
  redirect(error ? `${back}?error=${error.code === "42501" ? "members" : reason(error.code)}#take-part` : `${back}#take-part`);
}

export async function joinEventClub(form: FormData): Promise<void> {
  const { supabase, back } = await start(form);
  const slug = String(form.get("club") ?? "");
  if (!SLUG.test(slug)) redirect(back);
  const { error } = await supabase.rpc("join_club", { p_slug: slug });
  redirect(`${back}${error ? "?error=failed" : ""}#take-part`);
}

export async function submitEventEntry(form: FormData): Promise<void> {
  const { event, supabase, back } = await start(form);
  const catchId = String(form.get("catch") ?? "");
  if (!UUID.test(catchId)) redirect(`${back}?error=eligible#take-part`);
  const { error } = await supabase.rpc("submit_entry", { p_event: event, p_catch: catchId });
  redirect(`${back}?${error ? `error=${reason(error.code)}` : "entered=1"}#take-part`);
}

export async function withdrawEventEntry(form: FormData): Promise<void> {
  const { supabase, back } = await start(form);
  const entry = String(form.get("entry") ?? "");
  if (UUID.test(entry)) await supabase.rpc("withdraw_entry", { p_entry: entry });
  redirect(`${back}#take-part`);
}
