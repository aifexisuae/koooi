import { connection } from "next/server";

import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

/** True when shops and the commerce.orders flag are both on (reserve online, pay at the shop). */
export async function commerceLive(): Promise<boolean> {
  if (!publicDataAvailable) return false;
  await connection();
  const { data } = await createPublicClient().rpc("get_flags", {});
  const on = (key: string) => (data ?? []).some((f) => f.key === key && f.enabled);
  return on("shops.offers") && on("commerce.orders");
}

/** Paise to a rupee string in the reader's locale. */
export function formatMinor(locale: string, minor: number, currency = "INR"): string {
  return new Intl.NumberFormat(locale, { style: "currency", currency }).format(minor / 100);
}
