"use server";

import { redirect } from "next/navigation";

import { isLocale, type Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;

/** Join a verified club as a member (rules live in join_club). */
export async function joinClubFromList(form: FormData): Promise<void> {
  const l = String(form.get("locale") ?? "");
  const locale: Locale = isLocale(l) ? l : "ml";
  const slug = String(form.get("club") ?? "");
  const back = `/${locale}/clubs`;
  if (!authEnabled || !SLUG.test(slug)) redirect(back);
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims?.sub) redirect(`/${locale}/sign-in`);
  const { error } = await supabase.rpc("join_club", { p_slug: slug });
  redirect(error ? `${back}?error=1` : `${back}?joined=${slug}#club-${slug}`);
}
