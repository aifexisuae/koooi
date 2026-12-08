"use server";

import { redirect } from "next/navigation";

import { isLocale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

function localeFrom(form: FormData) {
  const l = String(form.get("locale") ?? "");
  return isLocale(l) ? l : "ml";
}

/** Marks every notification as read (mark_notifications_read). */
export async function markAllRead(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const supabase = await createClient();
  await supabase.rpc("mark_notifications_read", {});
  redirect(`/${locale}/notifications`);
}

/** Saves the per-category switches. Unticked boxes are not sent, so off = absent. */
export async function savePrefs(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const supabase = await createClient();
  for (const category of ["social", "moderation"]) {
    await supabase.rpc("set_notification_pref", {
      p_category: category,
      p_enabled: form.get(category) === "on",
    });
  }
  redirect(`/${locale}/notifications?saved=1#settings`);
}
