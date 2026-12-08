"use server";

import { redirect } from "next/navigation";

import { isLocale, type Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const DISTRICT = /^[A-Z]{2}(-[A-Z0-9]{2,4}){2}$/;
const LANGS = ["ml", "en", "hi", "ar"] as const;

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

function shopFrom(form: FormData, locale: Locale): string {
  const id = String(form.get("shop") ?? "");
  if (!UUID.test(id)) redirect(`/${locale}/merchant`);
  return id;
}

/** Money from a form field: empty → null; otherwise 0..1,000,000 with 2 decimals. */
function money(form: FormData, key: string): number | null | "bad" {
  const raw = String(form.get(key) ?? "").replace(/,/g, "").trim();
  if (raw === "") return null;
  const n = Number(raw);
  if (!Number.isFinite(n) || n < 0 || n > 1_000_000) return "bad";
  return Math.round(n * 100) / 100;
}

async function guard(form: FormData) {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  return { locale, supabase: await createClient() };
}

/** Apply to list a shop (pending until an admin verifies it). */
export async function applyShop(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const district = str(form, "district", 20);
  const name = str(form, "name", 80);
  const address = str(form, "address", 300);
  if (!DISTRICT.test(district) || name.length < 2 || address.length < 5) {
    redirect(`/${locale}/merchant?error=form#apply`);
  }
  const { data, error } = await supabase.rpc("apply_shop", {
    p_name: name,
    p_region_code: district,
    p_address: address,
    p_about: str(form, "about", 1000),
    p_phone: str(form, "phone", 20),
    p_hours: str(form, "hours", 200),
    p_pickup: form.get("pickup") === "on",
    p_delivery: form.get("delivery") === "on",
    p_evidence_note: str(form, "evidence", 1000),
  });
  if (error || !data) {
    redirect(`/${locale}/merchant?error=${error?.code === "54000" ? "limit" : "form"}#apply`);
  }
  redirect(`/${locale}/merchant/${data}`);
}

/** Join a shop with an owner's invite code. */
export async function joinShop(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const code = str(form, "code", 20);
  const { data, error } = await supabase.rpc("accept_shop_invite", { p_code: code });
  if (error || !data) redirect(`/${locale}/merchant?error=invite#join`);
  redirect(`/${locale}/merchant/${data}`);
}

/** Edit the shop profile (owner or manager). */
export async function updateShop(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const shop = shopFrom(form, locale);
  const district = str(form, "district", 20);
  const { error } = await supabase.rpc("update_shop", {
    p_shop: shop,
    p_name: str(form, "name", 80),
    p_region_code: DISTRICT.test(district) ? district : "",
    p_address: str(form, "address", 300),
    p_about: str(form, "about", 1000),
    p_phone: str(form, "phone", 20),
    p_hours: str(form, "hours", 200),
    p_pickup: form.get("pickup") === "on",
    p_delivery: form.get("delivery") === "on",
  });
  redirect(`/${locale}/merchant/${shop}${error ? "?error=form" : ""}#profile`);
}

/** Owner creates a single-use staff invite; the code is shown once. */
export async function createInvite(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const shop = shopFrom(form, locale);
  const role = form.get("role") === "manager" ? "manager" : "counter";
  const { data, error } = await supabase.rpc("create_shop_invite", { p_shop: shop, p_role: role });
  if (error || !data) redirect(`/${locale}/merchant/${shop}?error=${error?.code === "54000" ? "limit" : "form"}#staff`);
  redirect(`/${locale}/merchant/${shop}?invite=${encodeURIComponent(data)}#staff`);
}

/** Change a staff member's role, remove them, or leave. */
export async function setStaff(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const shop = shopFrom(form, locale);
  const user = String(form.get("user") ?? "");
  if (!UUID.test(user)) redirect(`/${locale}/merchant/${shop}#staff`);
  const role = String(form.get("role") ?? "");
  const { error } = await supabase.rpc("set_shop_staff", {
    p_shop: shop,
    p_user: user,
    p_role: orNull(["owner", "manager", "counter"].includes(role) ? role : null),
  });
  if (error?.code === "23514") redirect(`/${locale}/merchant/${shop}?error=owner#staff`);
  if (form.get("leaving") === "1" && !error) redirect(`/${locale}/merchant`);
  redirect(`/${locale}/merchant/${shop}${error ? "?error=form" : ""}#staff`);
}

/** Create or edit an offer; optionally publish it straight after saving. */
export async function saveOffer(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const shop = shopFrom(form, locale);
  const offerRaw = String(form.get("offer") ?? "");
  const offer = UUID.test(offerRaw) ? offerRaw : null;
  const back = `/${locale}/merchant/${shop}/offers/${offer ?? "new"}`;
  const texts: Record<string, { title: string; details: string; terms: string }> = {};
  for (const l of LANGS) {
    const title = str(form, `title_${l}`, 100);
    if (title.length >= 3) {
      texts[l] = { title, details: str(form, `details_${l}`, 1000), terms: str(form, `terms_${l}`, 1000) };
    }
  }
  const price = money(form, "price");
  const original = money(form, "original_price");
  // datetime-local has no zone; the form says which (India time for the pilot).
  const tz = /^[+-]\d{2}:\d{2}$/.test(String(form.get("tz"))) ? String(form.get("tz")) : "+05:30";
  const at = (key: string) => {
    const v = String(form.get(key) ?? "");
    return new Date(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(v) ? `${v}:00${tz}` : "invalid");
  };
  const starts = at("starts_at");
  const ends = at("ends_at");
  const maxClaims = Number(String(form.get("max_claims") ?? "").trim() || "NaN");
  const claimDays = Number(String(form.get("claim_days") ?? "7"));
  if (
    Object.keys(texts).length === 0 ||
    price === "bad" ||
    original === "bad" ||
    Number.isNaN(ends.getTime()) ||
    !Number.isInteger(claimDays) ||
    claimDays < 1 ||
    claimDays > 60
  ) {
    redirect(`${back}?error=form`);
  }
  const stock = String(form.get("stock") ?? "");
  const fulfilment = String(form.get("fulfilment") ?? "");
  const { data, error } = await supabase.rpc("save_offer", {
    p_shop: shop,
    p_offer: orNull(offer),
    p_texts: texts,
    p_price: orNull(price),
    p_original_price: orNull(original),
    p_starts_at: orNull(Number.isNaN(starts.getTime()) ? null : starts.toISOString()),
    p_ends_at: ends.toISOString(),
    p_stock: ["in_stock", "limited", "out_of_stock"].includes(stock) ? stock : "in_stock",
    p_fulfilment: ["pickup", "delivery", "both"].includes(fulfilment) ? fulfilment : "pickup",
    p_sponsored: form.get("sponsored") === "on",
    p_max_claims: orNull(Number.isInteger(maxClaims) && maxClaims > 0 ? maxClaims : null),
    p_claim_days: claimDays,
  });
  if (error || !data) redirect(`${back}?error=form`);
  if (form.get("publish") === "1") {
    const { error: pubError } = await supabase.rpc("set_offer_state", { p_offer: data, p_state: "published" });
    if (pubError) redirect(`/${locale}/merchant/${shop}/offers/${data}?error=publish`);
  }
  redirect(`/${locale}/merchant/${shop}#offers`);
}

/** Publish or archive an offer from the list. */
export async function moveOffer(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const shop = shopFrom(form, locale);
  const offer = String(form.get("offer") ?? "");
  const state = form.get("state") === "published" ? "published" : "archived";
  if (!UUID.test(offer)) redirect(`/${locale}/merchant/${shop}#offers`);
  const { error } = await supabase.rpc("set_offer_state", { p_offer: offer, p_state: state });
  redirect(`/${locale}/merchant/${shop}${error ? "?error=publish" : ""}#offers`);
}

/** Counter redemption. Result goes back to the redeem form. */
export async function redeemCode(form: FormData): Promise<void> {
  const { locale, supabase } = await guard(form);
  const shop = shopFrom(form, locale);
  const code = str(form, "code", 20).toUpperCase().replace(/[^A-Z0-9]/g, "");
  const amount = money(form, "amount");
  const back = `/${locale}/merchant/${shop}`;
  if (code.length < 6 || amount === "bad") redirect(`${back}?redeem=failed#redeem`);
  const { data, error } = await supabase.rpc("redeem_claim", {
    p_shop: shop,
    p_code: code,
    p_purchase_amount: amount === null ? undefined : amount,
  });
  if (error?.code === "54000") redirect(`${back}?redeem=paused#redeem`);
  const row = data?.[0];
  if (error || !row?.ok) redirect(`${back}?redeem=failed#redeem`);
  redirect(`${back}?redeem=ok&title=${encodeURIComponent(row.title ?? "")}#redeem`);
}
