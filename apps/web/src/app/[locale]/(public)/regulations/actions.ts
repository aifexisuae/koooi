"use server";

import { redirect } from "next/navigation";

import { isLocale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** "Got it": marks a rule as seen by the signed-in angler (S14-03). */
export async function acknowledgeRegulation(form: FormData): Promise<void> {
  const l = String(form.get("locale") ?? "");
  const locale = isLocale(l) ? l : "ml";
  const id = String(form.get("id") ?? "");
  const back = String(form.get("back") ?? "");
  const query = /^[a-z_=&A-Z0-9-]*$/.test(back) ? back : "";
  if (!authEnabled || !UUID.test(id)) redirect(`/${locale}/regulations`);
  const supabase = await createClient();
  await supabase.rpc("acknowledge_regulation", { p_regulation_id: id });
  redirect(`/${locale}/regulations${query ? `?${query}` : ""}#r-${id}`);
}
