"use server";

import { redirect } from "next/navigation";

import { defaultLocale, isLocale, type Locale } from "@/i18n/config";
import { getCurrentUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { gearCategories } from "./gear";

function localeFrom(form: FormData): Locale {
  const value = form.get("locale");
  return typeof value === "string" && isLocale(value) ? value : defaultLocale;
}

function text(form: FormData, key: string, max: number): string | undefined {
  const v = String(form.get(key) ?? "").trim();
  return v ? v.slice(0, max) : undefined;
}

/**
 * Adds a gear item with save_gear_item. The database sets the owner,
 * checks the type and dates, and enforces the per-angler limit.
 */
export async function saveGear(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled || !(await getCurrentUser())) redirect(`/${locale}/sign-in`);
  const back = (q: string) => redirect(`/${locale}/account?gear=${q}#gear`);

  const name = text(form, "name", 120);
  const category = String(form.get("category") ?? "");
  const purchased = text(form, "purchased_at", 10);
  const priceRaw = text(form, "price_paid", 12)?.replace(",", ".");
  const price = priceRaw === undefined ? undefined : Number(priceRaw);
  if (
    !name ||
    !(gearCategories as readonly string[]).includes(category) ||
    (purchased !== undefined && !/^\d{4}-\d{2}-\d{2}$/.test(purchased)) ||
    (price !== undefined && (!Number.isFinite(price) || price < 0 || price > 1e7))
  ) {
    back("error");
  }

  const supabase = await createClient();
  const { error } = await supabase.rpc("save_gear_item", {
    p_name: name!,
    p_category: category,
    p_brand: text(form, "brand", 80),
    p_model: text(form, "model", 80),
    p_series: text(form, "series", 80),
    p_purchased_at: purchased,
    p_price_paid: price,
    p_notes: text(form, "notes", 1000),
  });
  back(error ? "error" : "saved");
}
