"use server";

import { redirect } from "next/navigation";

import { isLocale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export async function cancelClaim(form: FormData): Promise<void> {
  const l = String(form.get("locale") ?? "");
  const locale = isLocale(l) ? l : "ml";
  if (!authEnabled) redirect(`/${locale}`);
  const claim = String(form.get("claim") ?? "");
  if (UUID.test(claim)) await (await createClient()).rpc("cancel_claim", { p_claim: claim });
  redirect(`/${locale}/my-offers`);
}
