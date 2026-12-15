import { cacheLife } from "next/cache";

import type { FunctionReturns } from "@koooi/contracts";
import type { Locale } from "@/i18n/config";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

export type Regulation = FunctionReturns<"list_regulations">[number];

export const REGULATION_CATEGORIES = [
  "season",
  "size_limit",
  "bag_limit",
  "gear_restriction",
  "licence",
  "general",
] as const;

/**
 * Fishing rules (S14-03) in [locale], as a guest sees them, cached for a few
 * minutes. Empty while regulations.public is off or without a backend.
 */
export async function loadRegulations(locale: Locale): Promise<Regulation[]> {
  "use cache";
  cacheLife("minutes");
  if (!publicDataAvailable) return [];
  const { data, error } = await createPublicClient().rpc("list_regulations", { p_locale: locale });
  if (error || !data) return [];
  return data;
}
