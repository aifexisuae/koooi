import { connection } from "next/server";

import type { Locale } from "@/i18n/config";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

/** True when the shops.offers flag is on and a backend is configured. */
export async function shopsLive(): Promise<boolean> {
  if (!publicDataAvailable) return false;
  await connection();
  const { data } = await createPublicClient().rpc("get_flags", {});
  return (data ?? []).some((f) => f.key === "shops.offers" && f.enabled);
}

export async function loadDirectory(locale: Locale, district?: string) {
  const supabase = createPublicClient();
  const [shops, offers] = await Promise.all([
    supabase.rpc("list_shops", { p_locale: locale, p_region_code: district }),
    supabase.rpc("list_offers", { p_locale: locale, p_region_code: district }),
  ]);
  return { shops: shops.data ?? [], offers: offers.data ?? [] };
}

export async function loadShop(locale: Locale, slug: string) {
  const supabase = createPublicClient();
  const [shop, offers] = await Promise.all([
    supabase.rpc("get_shop", { p_slug: slug, p_locale: locale }),
    supabase.rpc("list_offers", { p_locale: locale, p_shop_slug: slug }),
  ]);
  return { shop: shop.data?.[0] ?? null, offers: offers.data ?? [] };
}

export type PublicOffer = Awaited<ReturnType<typeof loadDirectory>>["offers"][number];
