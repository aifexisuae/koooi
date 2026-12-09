"use server";

// Merchant actions for products, stock and orders (S10). Anglers reserve
// online and pay the shop at pickup; no payments go through KOOOI. Every
// rule (roles, prices, stock floors, order steps) is enforced by the
// database functions; these actions only parse the form and report back.
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { isLocale, type Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const LANGS = ["ml", "en", "hi", "ar"] as const;

function str(form: FormData, key: string, max: number): string {
  return String(form.get(key) ?? "").trim().slice(0, max);
}

function uuid(form: FormData, key: string): string | null {
  const v = String(form.get(key) ?? "");
  return UUID.test(v) ? v : null;
}

async function guard(form: FormData) {
  const raw = String(form.get("locale") ?? "");
  const locale: Locale = isLocale(raw) ? raw : "ml";
  if (!authEnabled) redirect(`/${locale}`);
  const shop = uuid(form, "shop");
  if (!shop) redirect(`/${locale}/merchant`);
  return { locale, shop, supabase: await createClient() };
}

/** Fresh pages for this shop after a change (orders, stock and products). */
function changed(locale: Locale, shop: string) {
  revalidatePath(`/${locale}/merchant/${shop}`, "layout");
}

/** Rupees as typed (e.g. "450" or "450.50") to paise; null when invalid. */
function paise(raw: string): number | null {
  const v = raw.replace(/,/g, "").trim();
  if (!/^\d{1,7}(\.\d{1,2})?$/.test(v)) return null;
  const n = Math.round(Number(v) * 100);
  return n >= 1 ? n : null;
}

/** Create or edit a product's names; optionally start selling it. */
export async function saveProduct(form: FormData): Promise<void> {
  const { locale, shop, supabase } = await guard(form);
  const product = uuid(form, "product");
  const base = `/${locale}/merchant/${shop}/products`;
  const texts: Record<string, { name: string; description: string }> = {};
  for (const l of LANGS) {
    const name = str(form, `name_${l}`, 120);
    if (name.length >= 2) texts[l] = { name, description: str(form, `description_${l}`, 2000) };
  }
  if (Object.keys(texts).length === 0) redirect(`${base}/${product ?? "new"}?error=form`);
  const { data, error } = await supabase.rpc("save_product", {
    p_shop: shop,
    p_product: (product ?? null) as string,
    p_texts: texts,
    p_pickup: true,
    p_delivery: false,
  });
  changed(locale, shop);
  if (error || !data) redirect(`${base}/${product ?? "new"}?error=form`);
  if (form.get("sell") === "1") {
    const { error: sellError } = await supabase.rpc("set_product_state", { p_product: data, p_state: "active" });
  changed(locale, shop);
    if (sellError) redirect(`${base}/${data}?error=sell`);
  }
  redirect(`${base}/${data}?saved=1`);
}

/** Add or edit a size/pack with its price. */
export async function saveVariant(form: FormData): Promise<void> {
  const { locale, shop, supabase } = await guard(form);
  const product = uuid(form, "product");
  if (!product) redirect(`/${locale}/merchant/${shop}/products`);
  const back = `/${locale}/merchant/${shop}/products/${product}`;
  const price = paise(String(form.get("price") ?? ""));
  const label = str(form, "label", 60);
  if (price === null || label.length < 1) redirect(`${back}?error=form#options`);
  const { error } = await supabase.rpc("save_variant", {
    p_product: product,
    p_variant: (uuid(form, "variant") ?? null) as string,
    p_label: label,
    p_price_minor: price,
    p_sku: str(form, "sku", 40),
    p_active: form.get("active") !== "off",
  });
  changed(locale, shop);
  redirect(`${back}${error ? "?error=form" : ""}#options`);
}

/** Start or stop selling a product. */
export async function setProductState(form: FormData): Promise<void> {
  const { locale, shop, supabase } = await guard(form);
  const product = uuid(form, "product");
  const state = form.get("state") === "active" ? "active" : "archived";
  if (!product) redirect(`/${locale}/merchant/${shop}/products`);
  const { error } = await supabase.rpc("set_product_state", { p_product: product, p_state: state });
  changed(locale, shop);
  redirect(`/${locale}/merchant/${shop}/products${error ? "?error=sell" : ""}`);
}

/** Count stock in or out for one size/pack (any shop staff). */
export async function adjustStock(form: FormData): Promise<void> {
  const { locale, shop, supabase } = await guard(form);
  const variant = uuid(form, "variant");
  const delta = Number(String(form.get("delta") ?? "").replace("−", "-").trim());
  const back = `/${locale}/merchant/${shop}/products`;
  if (!variant || !Number.isInteger(delta) || delta === 0) redirect(`${back}?error=form`);
  const { error } = await supabase.rpc("adjust_stock", {
    p_variant: variant,
    p_delta: delta,
    p_note: str(form, "note", 200),
  });
  changed(locale, shop);
  redirect(`${back}${error ? `?error=${error.code === "23514" ? "stock" : "form"}` : ""}#v-${variant}`);
}

/** Move an order along (accepted, ready, collected) or decline it with a reason. */
export async function setOrderState(form: FormData): Promise<void> {
  const { locale, shop, supabase } = await guard(form);
  const order = uuid(form, "order");
  const state = String(form.get("state") ?? "");
  const back = `/${locale}/merchant/${shop}/orders`;
  if (!order || !["accepted", "ready", "collected", "declined"].includes(state)) redirect(back);
  const note = str(form, "reason", 300);
  if (state === "declined" && note.length < 3) redirect(`${back}?error=decline#o-${order}`);
  const { error } = await supabase.rpc("set_order_state", { p_order: order, p_state: state, p_note: note });
  changed(locale, shop);
  redirect(`${back}${error ? "?error=state" : ""}#o-${order}`);
}
