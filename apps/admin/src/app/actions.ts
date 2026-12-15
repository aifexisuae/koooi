"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { authEnabled } from "@/lib/config";
import { requireStaff } from "@/lib/staff";
import { createClient } from "@/lib/supabase";

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/** Email one-time code. Staff accounts are never created here. */
export async function sendCode(form: FormData): Promise<void> {
  if (!authEnabled) redirect("/");
  const email = String(form.get("email") ?? "").trim().toLowerCase();
  if (!EMAIL.test(email) || email.length > 254) redirect("/sign-in?error=email");
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithOtp({ email, options: { shouldCreateUser: false } });
  // Same answer whether or not the address exists.
  if (error && error.status === 429) redirect("/sign-in?error=too_many");
  redirect(`/sign-in?sent=${encodeURIComponent(email)}`);
}

export async function verifyCode(form: FormData): Promise<void> {
  if (!authEnabled) redirect("/");
  const email = String(form.get("email") ?? "").trim().toLowerCase();
  const token = String(form.get("code") ?? "").replace(/\s/g, "");
  if (!EMAIL.test(email) || !/^\d{6,10}$/.test(token)) {
    redirect(`/sign-in?sent=${encodeURIComponent(email)}&error=code`);
  }
  const supabase = await createClient();
  const { error } = await supabase.auth.verifyOtp({ email, token, type: "email" });
  if (error) redirect(`/sign-in?sent=${encodeURIComponent(email)}&error=code`);
  redirect("/mfa");
}

export type Enrollment = { factorId: string; qr: string; secret: string } | { error: string };

/** Starts authenticator (TOTP) set-up; stale unverified factors are removed first. */
export async function startEnrollment(): Promise<Enrollment> {
  if (!authEnabled) return { error: "unavailable" };
  const supabase = await createClient();
  const { data: user } = await supabase.auth.getUser();
  if (!user.user) return { error: "signed_out" };
  const { data: factors } = await supabase.auth.mfa.listFactors();
  if (factors?.totp.some((f) => f.status === "verified")) return { error: "already_enrolled" };
  for (const f of factors?.all ?? []) {
    if (f.status !== "verified") await supabase.auth.mfa.unenroll({ factorId: f.id });
  }
  const { data, error } = await supabase.auth.mfa.enroll({
    factorType: "totp",
    friendlyName: "Koooi admin",
  });
  if (error || !data) return { error: "enroll_failed" };
  return { factorId: data.id, qr: data.totp.qr_code, secret: data.totp.secret };
}

/** Checks an authenticator code; success upgrades the session to aal2. */
export async function verifyFactor(form: FormData): Promise<void> {
  if (!authEnabled) redirect("/");
  const factorId = String(form.get("factor_id") ?? "");
  const code = String(form.get("code") ?? "").replace(/\s/g, "");
  if (!/^[0-9a-f-]{36}$/.test(factorId) || !/^\d{6}$/.test(code)) redirect("/mfa?error=code");
  const supabase = await createClient();
  const { error } = await supabase.auth.mfa.challengeAndVerify({ factorId, code });
  if (error) redirect("/mfa?error=code");
  redirect("/");
}

export async function signOut(): Promise<void> {
  if (authEnabled) {
    const supabase = await createClient();
    await supabase.auth.signOut();
  }
  redirect("/sign-in");
}

function reasonFrom(form: FormData): string {
  return String(form.get("reason") ?? "").trim().slice(0, 300);
}

/** Flag switch through set_flag (admin, aal2, reason, audited in the database). */
export async function setFlag(form: FormData): Promise<void> {
  await requireStaff();
  const key = String(form.get("key") ?? "");
  const enabled = form.get("enabled") === "true";
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#flags");
  const supabase = await createClient();
  const { error } = await supabase.rpc("set_flag", {
    p_key: key,
    p_enabled: enabled,
    p_rules: {},
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=flag"}#flags`);
}

/** Approve or retire a species (curator or admin, aal2, reason, audited). */
export async function setSpeciesState(form: FormData): Promise<void> {
  await requireStaff();
  const slug = String(form.get("slug") ?? "");
  const state = String(form.get("state") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#species");
  if (!["approved", "retired", "draft"].includes(state)) redirect("/?error=denied#species");
  const supabase = await createClient();
  const { error } = await supabase.rpc("set_species_review_state", {
    p_slug: slug,
    p_state: state,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=species"}#species`);
}

const LOCALES = ["ml", "en", "hi", "ar"] as const;

/** Save one language's species name (curator, aal2, reason, audited). */
export async function saveSpeciesName(form: FormData): Promise<void> {
  await requireStaff();
  const slug = String(form.get("slug") ?? "");
  const locale = String(form.get("locale") ?? "");
  const name = String(form.get("common_name") ?? "").trim();
  const description = String(form.get("description") ?? "").trim();
  const reason = reasonFrom(form);
  const back = `/species/${encodeURIComponent(slug)}`;
  if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(slug)) redirect("/?error=denied#species");
  if (!(LOCALES as readonly string[]).includes(locale) || name.length < 1 || name.length > 80) {
    redirect(`${back}?error=invalid`);
  }
  if (reason.length < 5) redirect(`${back}?error=reason`);
  const supabase = await createClient();
  const { error } = await supabase.rpc("set_species_name", {
    p_slug: slug,
    p_locale: locale,
    p_common_name: name,
    p_reason: reason,
    p_description: description || undefined,
  });
  revalidatePath(back);
  redirect(`${back}?${error ? "error=denied" : `saved=${locale}`}`);
}

/** Accept or reject an angler's species suggestion (curator, aal2, reason). */
export async function resolveSuggestion(form: FormData): Promise<void> {
  await requireStaff();
  const id = String(form.get("id") ?? "");
  const state = String(form.get("state") ?? "");
  const slug = String(form.get("species") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#suggestions");
  if (!["accepted", "rejected"].includes(state)) redirect("/?error=denied#suggestions");
  const supabase = await createClient();
  const { error } = await supabase.rpc("resolve_species_suggestion", {
    p_id: id,
    p_state: state,
    p_reason: reason,
    p_species_slug: slug || undefined,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=suggestion"}#suggestions`);
}

const SEVERITIES = ["info", "caution", "danger"] as const;

/** Post a district or state safety notice (curator, aal2, reason, audited). */
export async function postAdvisory(form: FormData): Promise<void> {
  await requireStaff();
  const region = String(form.get("region") ?? "");
  const severity = String(form.get("severity") ?? "");
  const hours = Number(form.get("hours"));
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#advisories");
  if (
    !/^[A-Z]{2}(-[A-Z0-9]{2,4}){0,2}$/.test(region) ||
    !(SEVERITIES as readonly string[]).includes(severity) ||
    !Number.isInteger(hours) ||
    hours < 1 ||
    hours > 24 * 31
  ) {
    redirect("/?error=denied#advisories");
  }
  const texts: Record<string, { title: string; body?: string }> = {};
  for (const l of LOCALES) {
    const title = String(form.get(`title_${l}`) ?? "").trim().slice(0, 120);
    const body = String(form.get(`body_${l}`) ?? "").trim().slice(0, 1000);
    if (title) texts[l] = body ? { title, body } : { title };
  }
  if (!texts.en) redirect("/?error=english#advisories");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_post_advisory", {
    p_region_code: region,
    p_severity: severity,
    p_ends_at: new Date(Date.now() + hours * 3_600_000).toISOString(),
    p_texts: texts,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=advisory"}#advisories`);
}

/** Withdraw a live notice early (curator, aal2, reason, audited). */
export async function withdrawAdvisory(form: FormData): Promise<void> {
  await requireStaff();
  const id = String(form.get("id") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#advisories");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_withdraw_advisory", { p_id: id, p_reason: reason });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=advisory"}#advisories`);
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Remove or restore a reported post or comment (moderator, aal2, reason, audited). */
export async function moderate(form: FormData): Promise<void> {
  await requireStaff();
  const kind = String(form.get("kind") ?? "");
  const id = String(form.get("id") ?? "");
  const decision = String(form.get("decision") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#moderation");
  if (!["post", "comment"].includes(kind) || !UUID.test(id) || !["remove", "restore"].includes(decision)) {
    redirect("/?error=denied#moderation");
  }
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_moderate", {
    p_kind: kind,
    p_id: id,
    p_decision: decision,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=moderation"}#moderation`);
}

/** Decide an appeal; the database refuses the moderator who removed the item. */
export async function decideAppeal(form: FormData): Promise<void> {
  await requireStaff();
  const id = String(form.get("id") ?? "");
  const decision = String(form.get("decision") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#appeals");
  if (!UUID.test(id) || !["uphold", "overturn"].includes(decision)) redirect("/?error=denied#appeals");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_decide_appeal", {
    p_appeal_id: id,
    p_decision: decision,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=appeal"}#appeals`);
}

const TOPICS = ["guide", "species", "safety", "conservation", "news"] as const;
const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;

/** Save an article draft in up to four languages (curator, aal2, reason, audited). */
export async function saveArticle(form: FormData): Promise<void> {
  await requireStaff();
  const slug = String(form.get("slug") ?? "").trim().toLowerCase();
  const topic = String(form.get("topic") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#articles");
  if (!SLUG.test(slug) || slug.length > 80 || !(TOPICS as readonly string[]).includes(topic)) {
    redirect("/?error=denied#articles");
  }
  const texts: Record<string, { title: string; summary?: string; body: string }> = {};
  for (const l of LOCALES) {
    const title = String(form.get(`title_${l}`) ?? "").trim().slice(0, 140);
    const summary = String(form.get(`summary_${l}`) ?? "").trim().slice(0, 300);
    const body = String(form.get(`body_${l}`) ?? "").trim().slice(0, 20000);
    if (title && body) texts[l] = summary ? { title, summary, body } : { title, body };
  }
  if (!texts.en) redirect("/?error=article#articles");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_save_article", {
    p_slug: slug,
    p_topic: topic,
    p_texts: texts,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=article"}#articles`);
}

/** Submit, publish (another curator), reject or archive an article. */
export async function moveArticle(form: FormData): Promise<void> {
  await requireStaff();
  const slug = String(form.get("slug") ?? "");
  const action = String(form.get("action") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#articles");
  if (!SLUG.test(slug) || !["submit", "publish", "reject", "archive"].includes(action)) {
    redirect("/?error=denied#articles");
  }
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_article_transition", {
    p_slug: slug,
    p_action: action,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=article"}#articles`);
}

/** Answer or close a support ticket (support role, aal2, reason, audited). */
export async function answerTicket(form: FormData): Promise<void> {
  await requireStaff();
  const id = String(form.get("id") ?? "");
  const body = String(form.get("body") ?? "").trim().slice(0, 4000);
  const close = form.get("close") === "1";
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#support");
  if (!UUID.test(id) || (!close && body.length < 2)) redirect("/?error=denied#support");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_answer_ticket", {
    p_ticket_id: id,
    p_body: body,
    p_close: close,
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=ticket"}#support`);
}

/** Verify, reject or suspend a shop (admin, MFA, reason, audited). */
export async function decideShop(form: FormData): Promise<void> {
  await requireStaff();
  const id = String(form.get("id") ?? "");
  const state = String(form.get("state") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#shops");
  if (!UUID.test(id) || !["verified", "rejected", "suspended"].includes(state)) redirect("/?error=denied#shops");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_set_shop_state", { p_shop: id, p_state: state, p_reason: reason });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=shop"}#shops`);
}

export async function decideClub(form: FormData): Promise<void> {
  await requireStaff();
  const id = String(form.get("id") ?? "");
  const state = String(form.get("state") ?? "");
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#clubs");
  if (!UUID.test(id) || !["verified", "rejected", "suspended"].includes(state)) redirect("/?error=denied#clubs");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_set_club_state", { p_club: id, p_state: state, p_reason: reason });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=club"}#clubs`);
}

const REG_CATEGORIES = ["season", "bag_limit", "size_limit", "gear_restriction", "licence", "general"];
const REGION_CODE = /^[A-Z]{2}(-[A-Z0-9]{1,4}){0,3}$/;
const DATE = /^\d{4}-\d{2}-\d{2}$/;

/** Creates or edits a fishing regulation (S14-03); audited by the RPC. */
export async function saveRegulation(form: FormData): Promise<void> {
  await requireStaff();
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#regulations");
  const id = String(form.get("id") ?? "");
  const region = String(form.get("region") ?? "");
  const category = String(form.get("category") ?? "");
  const speciesSlug = String(form.get("species") ?? "").trim();
  const from = String(form.get("from") ?? "");
  const until = String(form.get("until") ?? "");
  if (
    (id && !UUID.test(id)) ||
    !REGION_CODE.test(region) ||
    !REG_CATEGORIES.includes(category) ||
    (speciesSlug && !SLUG.test(speciesSlug)) ||
    !DATE.test(from) ||
    (until && !DATE.test(until))
  ) {
    redirect("/?error=denied#regulations");
  }
  const texts: Record<string, { title: string; body: string }> = {};
  for (const l of LOCALES) {
    const title = String(form.get(`title_${l}`) ?? "").trim().slice(0, 140);
    const body = String(form.get(`body_${l}`) ?? "").trim().slice(0, 4000);
    if (title) texts[l] = { title, body };
  }
  if (!texts.en) redirect("/?error=english#regulations");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_save_regulation", {
    p_id: id || undefined,
    p_region_code: region,
    p_species_slug: speciesSlug || undefined,
    p_category: category,
    p_effective_from: from,
    p_effective_until: until || undefined,
    p_texts: texts,
    p_indicative: form.get("indicative") === "1",
    p_reason: reason,
  });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=regulation"}#regulations`);
}

/** Deletes a fishing regulation; audited with its last values. */
export async function deleteRegulation(form: FormData): Promise<void> {
  await requireStaff();
  const reason = reasonFrom(form);
  if (reason.length < 5) redirect("/?error=reason#regulations");
  const id = String(form.get("id") ?? "");
  if (!UUID.test(id)) redirect("/?error=denied#regulations");
  const supabase = await createClient();
  const { error } = await supabase.rpc("admin_delete_regulation", { p_id: id, p_reason: reason });
  revalidatePath("/");
  redirect(`/?${error ? "error=denied" : "saved=regulation"}#regulations`);
}
