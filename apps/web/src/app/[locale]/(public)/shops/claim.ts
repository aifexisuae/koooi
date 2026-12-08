"use server";

import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export type ClaimState =
  | { ok: true; code: string; expiresAt: string }
  | { ok: false; reason: "signin" | "already" | "unavailable" }
  | undefined;

/** Claims an offer. The code comes back once, in the response, never in a URL. */
export async function claimOffer(_prev: ClaimState, form: FormData): Promise<ClaimState> {
  if (!authEnabled) return { ok: false, reason: "signin" };
  const offer = String(form.get("offer") ?? "");
  if (!UUID.test(offer)) return { ok: false, reason: "unavailable" };
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  if (!claims?.claims?.sub) return { ok: false, reason: "signin" };
  const { data, error } = await supabase.rpc("claim_offer", { p_offer: offer });
  if (error) return { ok: false, reason: error.code === "23505" ? "already" : "unavailable" };
  const row = data?.[0];
  if (!row) return { ok: false, reason: "unavailable" };
  return { ok: true, code: row.code, expiresAt: row.expires_at };
}

/** Counts a click on an offer (interest only; never a sale). */
export async function countClick(offer: string): Promise<void> {
  if (!UUID.test(offer)) return;
  const { createPublicClient } = await import("@/lib/supabase/public");
  await createPublicClient().rpc("record_offer_click", { p_offer: offer });
}

/** A fresh code for one of my open claims (the old one stops working). */
export async function newClaimCode(_prev: ClaimState, form: FormData): Promise<ClaimState> {
  if (!authEnabled) return { ok: false, reason: "signin" };
  const claim = String(form.get("claim") ?? "");
  if (!UUID.test(claim)) return { ok: false, reason: "unavailable" };
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("reissue_claim_code", { p_claim: claim });
  if (error || !data) return { ok: false, reason: "unavailable" };
  return { ok: true, code: data, expiresAt: String(form.get("expires") ?? "") };
}
