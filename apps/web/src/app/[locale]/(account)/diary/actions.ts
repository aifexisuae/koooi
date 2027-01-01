"use server";

import { redirect } from "next/navigation";

import { defaultLocale, isLocale, type Locale } from "@/i18n/config";
import { getCurrentUser } from "@/lib/auth";
import { authEnabled, supabasePublishableKey, supabaseUrl } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;

function localeFrom(form: FormData): Locale {
  const value = form.get("locale");
  return typeof value === "string" && isLocale(value) ? value : defaultLocale;
}

function text(form: FormData, key: string, max: number): string | null {
  const v = String(form.get(key) ?? "").trim();
  return v ? v.slice(0, max) : null;
}

/** Positive number within a sane range, scaled to an integer server unit. */
function scaled(form: FormData, key: string, factor: number): number | null | "bad" {
  const raw = String(form.get(key) ?? "").trim().replace(",", ".");
  if (!raw) return null;
  const n = Number(raw);
  if (!Number.isFinite(n) || n <= 0 || n > 1000) return "bad";
  return Math.round(n * factor);
}

const WATER_TYPES = ["sea", "backwater", "river", "lake", "reservoir", "pond", "canal"];

/**
 * The rough area the browser sent, rounded again here so an exact position
 * can never be stored. Only for a catch without a saved spot.
 */
function areaFrom(form: FormData): { lat: number; lng: number } | null {
  if (text(form, "spot", 40)) return null;
  const read = (key: string, max: number) => {
    const raw = text(form, key, 20);
    const n = raw === null ? NaN : Number(raw);
    return Number.isFinite(n) && Math.abs(n) <= max ? Math.round(n * 10) / 10 : null;
  };
  const lat = read("area_lat", 90);
  const lng = read("area_lng", 180);
  return lat === null || lng === null ? null : { lat, lng };
}

/** datetime-local value plus the browser offset (minutes, as JS reports). */
function parseLocal(value: string, offsetRaw: FormDataEntryValue | null): Date {
  const m = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})$/.exec(value);
  const offset = Number(offsetRaw ?? IST_OFFSET);
  if (!m || !Number.isInteger(offset) || Math.abs(offset) > 14 * 60) return new Date(NaN);
  const [, y, mo, d, h, mi] = m.map(Number);
  return new Date(Date.UTC(y, mo - 1, d, h, mi) + offset * 60_000);
}

/** India (UTC+5:30) as getTimezoneOffset reports it; the pilot region. */
const IST_OFFSET = -330;

/**
 * Logs a catch with save_catch. The form carries a client uuid made when the
 * page rendered, so a double submit saves one catch. The database enforces
 * ownership, species and locality rules.
 */
export async function saveCatch(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled || !(await getCurrentUser())) redirect(`/${locale}/sign-in`);

  const clientUuid = String(form.get("client_uuid") ?? "");
  const caught = parseLocal(String(form.get("caught_at") ?? ""), form.get("tz_offset"));
  const weight = scaled(form, "weight_kg", 1000);
  const length = scaled(form, "length_cm", 10);
  if (
    !UUID.test(clientUuid) ||
    Number.isNaN(caught.getTime()) ||
    caught.getTime() > Date.now() + 5 * 60_000 ||
    weight === "bad" ||
    length === "bad"
  ) {
    redirect(`/${locale}/diary?error=invalid`);
  }

  const water = text(form, "water", 20);
  const area = areaFrom(form);
  const supabase = await createClient();
  const { error } = await supabase.rpc("save_catch", {
    p_client_uuid: clientUuid,
    p_caught_at: caught.toISOString(),
    p_species_slug: text(form, "species", 80) ?? undefined,
    p_weight_g: weight ?? undefined,
    p_length_mm: length ?? undefined,
    p_bait: text(form, "bait", 120) ?? undefined,
    p_story: text(form, "story", 2000) ?? undefined,
    p_released: form.get("released") === "on",
    p_spot_id: text(form, "spot", 40) ?? undefined,
    p_water_type: water && WATER_TYPES.includes(water) ? water : undefined,
    p_lat: area?.lat,
    p_lng: area?.lng,
  });
  redirect(`/${locale}/diary?${error ? "error=save" : "saved=1"}`);
}

export async function deleteCatch(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled || !(await getCurrentUser())) redirect(`/${locale}/sign-in`);
  const id = String(form.get("id") ?? "");
  if (!/^[0-9a-f-]{36}$/.test(id)) redirect(`/${locale}/diary?error=invalid`);
  const supabase = await createClient();
  const { error } = await supabase.rpc("delete_catch", { p_id: id });
  redirect(`/${locale}/diary?${error ? "error=save" : "deleted=1"}`);
}

/**
 * Shares one of my catches to the community feed (publish_catch copies only
 * public fields), then asks publish-post-photo to add re-encoded photos.
 * A photo failure still leaves the post shared.
 */
export async function publishCatch(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled || !(await getCurrentUser())) redirect(`/${locale}/sign-in`);
  const id = String(form.get("id") ?? "");
  const district = String(form.get("district") ?? "");
  const caption = text(form, "caption", 2000);
  if (!/^[0-9a-f-]{36}$/.test(id)) redirect(`/${locale}/diary?error=invalid`);
  const supabase = await createClient();
  const { data: postId, error } = await supabase.rpc("publish_catch", {
    p_catch_id: id,
    p_body: caption ?? undefined,
    p_locale: locale,
    p_region_code: /^[A-Z]{2}(-[A-Z0-9]{2,4}){2}$/.test(district) ? district : undefined,
  });
  if (error || !postId) {
    const key = error?.code === "55000" ? "publishOff" : "publish";
    redirect(`/${locale}/diary?error=${key}#catch-${id}`);
  }
  const { data } = await supabase.auth.getSession();
  const token = data.session?.access_token;
  if (token) {
    await fetch(`${supabaseUrl}/functions/v1/publish-post-photo`, {
      method: "POST",
      headers: {
        authorization: `Bearer ${token}`,
        apikey: supabasePublishableKey,
        "content-type": "application/json",
      },
      body: JSON.stringify({ post_id: postId }),
      cache: "no-store",
    }).catch(() => null);
  }
  redirect(`/${locale}/diary?published=1#catch-${id}`);
}
