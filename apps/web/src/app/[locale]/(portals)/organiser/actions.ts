"use server";

import { redirect } from "next/navigation";

import { isLocale, type Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const DISTRICT = /^[A-Z]{2}(-[A-Z0-9]{2,4}){2}$/;
const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const LANGS = ["ml", "en", "hi", "ar"] as const;
const WATERS = ["backwater", "river", "sea", "reservoir", "pond", "lake", "canal"];

/** SQL NULL for an optional argument (the generated types mark all as required). */
function orNull<T>(v: T | null | undefined): T {
  return (v ?? null) as T;
}

function str(form: FormData, key: string, max: number): string {
  return String(form.get(key) ?? "").trim().slice(0, max);
}

function localeFrom(form: FormData): Locale {
  const l = String(form.get("locale") ?? "");
  return isLocale(l) ? l : "ml";
}

function idFrom(form: FormData, key: string, locale: Locale): string {
  const id = String(form.get(key) ?? "");
  if (!UUID.test(id)) redirect(`/${locale}/organiser`);
  return id;
}

async function guard(form: FormData) {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  return { locale, supabase: await createClient() };
}

/** Register a club (pending until an admin verifies it). */
export async function applyClub(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const district = str(form, "district", 20);
  const name = str(form, "name", 80);
  if (!DISTRICT.test(district) || name.length < 2) redirect(`/${locale}/organiser?error=form#apply`);
  const { data, error } = await supabase.rpc("apply_club", {
    p_name: name,
    p_region_code: district,
    p_about: str(form, "about", 1000),
    p_contact: str(form, "contact", 200),
    p_evidence_note: str(form, "evidence", 1000),
  });
  if (error || !data) {
    redirect(`/${locale}/organiser?error=${error?.code === "54000" ? "limit" : "form"}#apply`);
  }
  redirect(`/${locale}/organiser/${data}`);
}

/** Join a club as organiser with the owner's invite code. */
export async function joinClub(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const { data, error } = await supabase.rpc("accept_club_invite", { p_code: str(form, "code", 20) });
  if (error || !data) redirect(`/${locale}/organiser?error=invite#join`);
  redirect(`/${locale}/organiser/${data}`);
}

/** Edit the club profile (owner). */
export async function updateClub(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const district = str(form, "district", 20);
  const { error } = await supabase.rpc("update_club", {
    p_club: club,
    p_name: str(form, "name", 80),
    p_region_code: DISTRICT.test(district) ? district : "",
    p_about: str(form, "about", 1000),
    p_contact: str(form, "contact", 200),
  });
  redirect(`/${locale}/organiser/${club}${error ? "?error=form" : ""}#profile`);
}

export type InviteState = { ok: true; code: string } | { ok: false } | undefined;

/** Owner creates a single-use organiser invite. The code comes back once, never in a URL. */
export async function createClubInvite(_prev: InviteState, form: FormData): Promise<InviteState> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const { data, error } = await supabase.rpc("create_club_invite", { p_club: club });
  if (error || !data) return { ok: false };
  return { ok: true, code: data };
}

/** Change a member's role, remove them, or leave. */
export async function setClubMember(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const user = String(form.get("user") ?? "");
  if (!UUID.test(user)) redirect(`/${locale}/organiser/${club}#members`);
  const role = String(form.get("role") ?? "");
  const { error } = await supabase.rpc("set_club_member", {
    p_club: club,
    p_user: user,
    p_role: orNull(["owner", "organiser", "member"].includes(role) ? role : null),
  });
  if (error?.code === "23514") redirect(`/${locale}/organiser/${club}?error=owner#members`);
  if (form.get("leaving") === "1" && !error) redirect(`/${locale}/organiser`);
  redirect(`/${locale}/organiser/${club}${error ? "?error=form" : ""}#members`);
}

/** Create or edit an event; optionally publish it straight after saving. */
export async function saveEvent(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const eventRaw = String(form.get("event") ?? "");
  const event = UUID.test(eventRaw) ? eventRaw : null;
  const back = `/${locale}/organiser/${club}/events/${event ?? "new"}`;
  const texts: Record<string, { title: string; rules: string }> = {};
  for (const l of LANGS) {
    const title = str(form, `title_${l}`, 100);
    if (title.length >= 3) texts[l] = { title, rules: str(form, `rules_${l}`, 4000) };
  }
  // datetime-local has no zone; the form says which (India time for the pilot).
  const tz = /^[+-]\d{2}:\d{2}$/.test(String(form.get("tz"))) ? String(form.get("tz")) : "+05:30";
  const at = (key: string) => {
    const v = String(form.get(key) ?? "");
    return new Date(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(v) ? `${v}:00${tz}` : "invalid");
  };
  const starts = at("starts_at");
  const ends = at("ends_at");
  const district = str(form, "district", 20);
  const maxEntries = Number(String(form.get("max_entries") ?? "3"));
  const scoring = String(form.get("scoring") ?? "");
  const species = form
    .getAll("species")
    .map(String)
    .filter((s) => SLUG.test(s))
    .slice(0, 50);
  const waters = form
    .getAll("waters")
    .map(String)
    .filter((w) => WATERS.includes(w));
  if (
    Object.keys(texts).length === 0 ||
    !DISTRICT.test(district) ||
    Number.isNaN(starts.getTime()) ||
    Number.isNaN(ends.getTime()) ||
    ends <= starts ||
    !Number.isInteger(maxEntries) ||
    maxEntries < 1 ||
    maxEntries > 20
  ) {
    redirect(`${back}?error=form`);
  }
  const { data, error } = await supabase.rpc("save_event", {
    p_club: club,
    p_event: orNull(event),
    p_texts: texts,
    p_region_code: district,
    p_starts_at: starts.toISOString(),
    p_ends_at: ends.toISOString(),
    p_water_types: waters,
    p_species_slugs: species,
    p_scoring: ["heaviest", "longest", "count"].includes(scoring) ? scoring : "heaviest",
    p_max_entries: maxEntries,
    p_members_only: form.get("members_only") === "on",
    p_sponsor_name: str(form, "sponsor", 80),
  });
  if (error || !data) redirect(`${back}?error=${error?.code === "55000" ? "locked" : "form"}`);
  if (form.get("publish") === "1") {
    const { error: pubError } = await supabase.rpc("set_event_state", { p_event: data, p_state: "published" });
    if (pubError) redirect(`/${locale}/organiser/${club}/events/${data}?error=publish`);
  }
  redirect(`/${locale}/organiser/${club}/events/${data}?saved=1`);
}

/** Publish or cancel an event. */
export async function moveEvent(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const event = idFrom(form, "event", locale);
  const state = form.get("state") === "published" ? "published" : "cancelled";
  const { error } = await supabase.rpc("set_event_state", { p_event: event, p_state: state });
  redirect(`/${locale}/organiser/${club}/events/${event}${error ? "?error=publish" : ""}`);
}

/** Accept or reject one entry (never the organiser's own; the database checks). */
export async function reviewEntry(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const event = idFrom(form, "event", locale);
  const entry = idFrom(form, "entry", locale);
  const state = form.get("state") === "accepted" ? "accepted" : "rejected";
  const { error } = await supabase.rpc("review_entry", {
    p_entry: entry,
    p_state: state,
    p_reason: orNull(str(form, "reason", 300) || null),
  });
  redirect(`/${locale}/organiser/${club}/events/${event}${error ? "?error=review" : ""}#review`);
}

/** Freeze the ranking as published results. */
export async function publishResults(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const club = idFrom(form, "club", locale);
  const event = idFrom(form, "event", locale);
  const { error } = await supabase.rpc("publish_results", { p_event: event });
  redirect(`/${locale}/organiser/${club}/events/${event}${error ? "?error=results" : ""}#results`);
}
