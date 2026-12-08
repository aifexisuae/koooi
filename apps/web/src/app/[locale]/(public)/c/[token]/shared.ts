import { connection } from "next/server";

import type { Locale } from "@/i18n/config";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

export type SharedCatch = {
  species_slug: string | null;
  common_name: string | null;
  scientific_name: string | null;
  local_name: string | null;
  caught_on: string;
  weight_g: number | null;
  length_mm: number | null;
  released: boolean;
  district: string | null;
};

const TOKEN = /^[A-Za-z0-9_-]{22}$/;

/** A shared catch card, or null when the link is unknown, revoked or off. */
export async function loadSharedCatch(
  token: string,
  locale: Locale,
): Promise<SharedCatch | null> {
  if (!TOKEN.test(token) || !publicDataAvailable) return null;
  await connection();
  const { data, error } = await createPublicClient().rpc("get_shared_catch", {
    p_token: token,
    p_locale: locale,
  });
  if (error || !data || data.length === 0) return null;
  return data[0] as SharedCatch;
}
