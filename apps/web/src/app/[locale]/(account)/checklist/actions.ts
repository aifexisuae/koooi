"use server";

import { redirect } from "next/navigation";

import { isLocale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ITEM = /^[a-z0-9_-]{1,40}$/;

function localeFrom(form: FormData) {
  const l = String(form.get("locale") ?? "");
  return isLocale(l) ? l : "ml";
}

/** Starts a checklist from a template (S14-02); the RPC checks ownership. */
export async function startChecklist(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const template = String(form.get("template") ?? "");
  if (!UUID.test(template)) redirect(`/${locale}/checklist?error=1`);
  const note = String(form.get("note") ?? "").trim().slice(0, 280);
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("start_checklist", {
    p_template_id: template,
    p_trip_note: note || undefined,
  });
  if (error || !data) redirect(`/${locale}/checklist?error=1`);
  redirect(`/${locale}/checklist/${data}`);
}

/** Ticks, unticks, completes ("Head out") or deletes one of my checklists. */
export async function updateChecklist(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const id = String(form.get("id") ?? "");
  if (!UUID.test(id)) redirect(`/${locale}/checklist`);
  const supabase = await createClient();
  const op = String(form.get("op") ?? "");
  if (op === "delete") {
    await supabase.rpc("delete_checklist", { p_session_id: id });
    redirect(`/${locale}/checklist`);
  }
  let failed = false;
  if (op === "complete") {
    failed = !!(await supabase.rpc("complete_checklist", { p_session_id: id })).error;
  } else {
    const item = String(form.get("item") ?? "");
    if (!ITEM.test(item)) redirect(`/${locale}/checklist/${id}`);
    failed = !!(
      await supabase.rpc("set_checklist_item", {
        p_session_id: id,
        p_item_id: item,
        p_checked: form.get("checked") === "1",
      })
    ).error;
  }
  redirect(`/${locale}/checklist/${id}${failed ? "?error=1" : `#${String(form.get("item") ?? "top")}`}`);
}
