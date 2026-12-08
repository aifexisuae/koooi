"use server";

import { redirect } from "next/navigation";

import { isLocale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const CATEGORIES = ["account", "app_problem", "safety", "privacy", "other"];
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function localeFrom(form: FormData) {
  const l = String(form.get("locale") ?? "");
  return isLocale(l) ? l : "ml";
}

/** Opens a ticket (open_ticket keeps the daily limit). */
export async function openTicket(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const category = String(form.get("category") ?? "");
  const subject = String(form.get("subject") ?? "").trim().slice(0, 120);
  const body = String(form.get("body") ?? "").trim().slice(0, 4000);
  if (!CATEGORIES.includes(category) || subject.length < 3 || body.length < 2) {
    redirect(`/${locale}/support?error=form#new`);
  }
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("open_ticket", {
    p_category: category,
    p_subject: subject,
    p_body: body,
  });
  if (error || !data) redirect(`/${locale}/support?error=${error?.code === "54000" ? "limit" : "form"}#new`);
  redirect(`/${locale}/support/${data}`);
}

/** Replies to my ticket, or closes it. */
export async function replyTicket(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const id = String(form.get("id") ?? "");
  if (!UUID.test(id)) redirect(`/${locale}/support`);
  const supabase = await createClient();
  if (form.get("close") === "1") {
    await supabase.rpc("close_ticket", { p_ticket_id: id });
    redirect(`/${locale}/support/${id}`);
  }
  const body = String(form.get("body") ?? "").trim().slice(0, 4000);
  if (body.length < 2) redirect(`/${locale}/support/${id}?error=form`);
  const { error } = await supabase.rpc("reply_ticket", { p_ticket_id: id, p_body: body });
  redirect(`/${locale}/support/${id}${error ? "?error=form" : ""}`);
}
