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
  const categories = ["social", "moderation"];
  // The reminder switches are on the form only while push is on.
  if (form.get("reminders") === "1") categories.push("tides", "gear", "clubs", "advisories");
  for (const category of categories) {
    await supabase.rpc("set_notification_pref", {
      p_category: category,
      p_enabled: form.get(category) === "on",
    });
  }
  redirect(`/${locale}/notifications?saved=1#settings`);
}

/** Saves this browser's push token for the signed-in member (S13-05). */
export async function registerWebPush(token: string): Promise<boolean> {
  if (!authEnabled || typeof token !== "string" || token.length < 20 || token.length > 4096) return false;
  const supabase = await createClient();
  const { error } = await supabase.rpc("register_device_token", { p_token: token, p_platform: "web" });
  return !error;
}

/** Forgets this browser's push token (the member turned push off here). */
export async function unregisterWebPush(token: string): Promise<void> {
  if (!authEnabled || typeof token !== "string") return;
  const supabase = await createClient();
  await supabase.rpc("unregister_device_token", { p_token: token });
}
