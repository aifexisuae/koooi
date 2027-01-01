"use server";

import { headers } from "next/headers";
import { redirect } from "next/navigation";

import { defaultLocale, isLocale, type Locale } from "@/i18n/config";
import { getCurrentUser } from "@/lib/auth";
import {
  authEnabled,
  supabasePublishableKey,
  supabaseUrl,
} from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

export type FormState =
  | { error?: AuthErrorKey; values?: Record<string, string> }
  | undefined;

export type AuthErrorKey =
  | "unavailable"
  | "invalidEmail"
  | "invalidCode"
  | "tooMany"
  | "nameRequired"
  | "homeRequired"
  | "termsRequired"
  | "adultRequired"
  | "generic";

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function localeFrom(form: FormData): Locale {
  const value = form.get("locale");
  return typeof value === "string" && isLocale(value) ? value : defaultLocale;
}

function rateLimited(status: number | undefined) {
  return status === 429;
}

/** Step 1: email a one-time code. New addresses get an account. */
export async function sendCode(
  _: FormState,
  form: FormData,
): Promise<FormState> {
  if (!authEnabled) return { error: "unavailable" };
  const locale = localeFrom(form);
  const email = String(form.get("email") ?? "")
    .trim()
    .toLowerCase();
  if (!EMAIL.test(email) || email.length > 254)
    return { error: "invalidEmail", values: { email } };

  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithOtp({
    email,
    options: { shouldCreateUser: true, data: { locale } },
  });
  if (error) {
    return {
      error: rateLimited(error.status) ? "tooMany" : "generic",
      values: { email },
    };
  }

  redirect(`/${locale}/sign-in/verify?email=${encodeURIComponent(email)}`);
}

/** Step 2: check the code and start the session. */
export async function verifyCode(
  _: FormState,
  form: FormData,
): Promise<FormState> {
  if (!authEnabled) return { error: "unavailable" };
  const locale = localeFrom(form);
  const email = String(form.get("email") ?? "")
    .trim()
    .toLowerCase();
  const token = String(form.get("code") ?? "").replace(/\s/g, "");
  if (!EMAIL.test(email)) return { error: "invalidEmail" };
  if (!/^\d{6,10}$/.test(token)) return { error: "invalidCode" };

  const supabase = await createClient();
  const { error } = await supabase.auth.verifyOtp({
    email,
    token,
    type: "email",
  });
  if (error)
    return { error: rateLimited(error.status) ? "tooMany" : "invalidCode" };

  redirect(`/${locale}/account`);
}

/** Google sign-in, only when the flag is on in the database. */
export async function signInWithGoogle(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}/sign-in?error=unavailable`);

  const supabase = await createClient();
  const { data: flags } = await supabase.rpc("get_flags", {});
  const googleOn = flags?.some((f) => f.key === "auth.google_web" && f.enabled);
  if (!googleOn) redirect(`/${locale}/sign-in?error=unavailable`);

  const origin = (await headers()).get("origin");
  const { data, error } = await supabase.auth.signInWithOAuth({
    provider: "google",
    options: {
      redirectTo: `${origin}/api/auth/callback?next=${encodeURIComponent(`/${locale}/account`)}`,
    },
  });
  if (error || !data.url) redirect(`/${locale}/sign-in?error=oauth`);
  redirect(data.url);
}

export async function signOut(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (authEnabled) {
    const supabase = await createClient();
    await supabase.auth.signOut();
  }
  redirect(`/${locale}`);
}

/**
 * Deletes the account through the delete-account Edge Function, which
 * checks the typed confirmation, removes photos and deletes every row.
 */
export async function deleteAccount(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const confirm = String(form.get("confirm") ?? "").trim();
  if (confirm !== "DELETE")
    redirect(`/${locale}/account?error=deleteConfirm#my-data`);
  const supabase = await createClient();
  const { data } = await supabase.auth.getSession();
  const token = data.session?.access_token;
  if (!token) redirect(`/${locale}/sign-in`);
  const res = await fetch(`${supabaseUrl}/functions/v1/delete-account`, {
    method: "POST",
    headers: {
      authorization: `Bearer ${token}`,
      apikey: supabasePublishableKey,
      "content-type": "application/json",
    },
    body: JSON.stringify({ confirm }),
    cache: "no-store",
  }).catch(() => null);
  if (!res?.ok) {
    const body = (await res?.json().catch(() => null)) as {
      error?: string;
    } | null;
    const key =
      body?.error === "staff_account" ? "deleteStaff" : "deleteFailed";
    redirect(`/${locale}/account?error=${key}#my-data`);
  }
  await supabase.auth.signOut();
  redirect(`/${locale}?deleted=1`);
}

/**
 * Saves profile basics. On first run it also records acceptance of the
 * current terms and privacy notice (versions come from server config).
 */
export async function saveProfile(
  _: FormState,
  form: FormData,
): Promise<FormState> {
  if (!authEnabled) return { error: "unavailable" };
  const user = await getCurrentUser();
  const formLocale = localeFrom(form);
  if (!user) redirect(`/${formLocale}/sign-in`);

  const displayName = String(form.get("displayName") ?? "").trim();
  const home = {
    homeName: String(form.get("homeName") ?? "").trim(),
    homeCountry: String(form.get("homeCountry") ?? ""),
    homeLat: String(form.get("homeLat") ?? ""),
    homeLng: String(form.get("homeLng") ?? ""),
  };
  const chosen = String(form.get("preferredLocale") ?? "");
  const preferredLocale = isLocale(chosen) ? chosen : formLocale;
  const firstRun = form.get("firstRun") === "1";
  const values = { displayName, ...home, preferredLocale };
  const fail = (error: AuthErrorKey): FormState => ({ error, values });

  if (displayName.length < 1 || displayName.length > 60)
    return fail("nameRequired");
  if (!home.homeName) return fail("homeRequired");

  const supabase = await createClient();

  if (firstRun) {
    if (form.get("acceptTerms") !== "on") return fail("termsRequired");
    const { data: config } = await supabase.rpc("get_config");
    const value = (key: string) => config?.find((c) => c.key === key)?.value;
    if (
      value("onboarding.require_adult_confirmation") === true &&
      form.get("adult") !== "on"
    ) {
      return fail("adultRequired");
    }
    if (form.get("adult") === "on") {
      // Recorded first: the backend refuses the terms without it when required.
      const { error } = await supabase.rpc("record_consent", {
        p_type: "age_18",
        p_version: "v1",
      });
      if (error) return fail("generic");
    }
    for (const [type, key] of [
      ["terms", "legal.terms_version"],
      ["privacy", "legal.privacy_version"],
    ] as const) {
      const version = value(key);
      if (typeof version !== "string") return fail("generic");
      const { error } = await supabase.rpc("record_consent", {
        p_type: type,
        p_version: version,
      });
      if (error) return fail(error.code === "22023" ? "adultRequired" : "generic");
    }
  }

  // A country and position come only with a newly chosen home; without them
  // the saved one stays. set_home_place checks and rounds the values.
  if (home.homeCountry) {
    const { error } = await supabase.rpc("set_home_place", {
      p_name: home.homeName,
      p_country_code: home.homeCountry,
      p_lat: Number(home.homeLat),
      p_lng: Number(home.homeLng),
    });
    if (error) return fail(error.code === "22023" ? "homeRequired" : "generic");
  }

  const { error } = await supabase
    .from("profiles")
    .update({
      display_name: displayName,
      locale: preferredLocale,
    })
    .eq("id", user.id);
  if (error) return fail("generic");

  redirect(`/${preferredLocale}/account?saved=1`);
}

/** A town from the search-places Edge Function. */
export type FoundTown = {
  name: string;
  area: string;
  country: string;
  country_code: string;
  lat: number;
  lng: number;
};

/** Towns anywhere in the world for the home location; null when it fails. */
export async function searchTowns(
  query: string,
  language: string,
): Promise<FoundTown[] | null> {
  if (!authEnabled || typeof query !== "string") return null;
  if (!(await getCurrentUser())) return null;
  const supabase = await createClient();
  const { data, error } = await supabase.functions.invoke<{ places: FoundTown[] }>(
    "search-places",
    { body: { query: query.slice(0, 80), language } },
  );
  return error || !Array.isArray(data?.places) ? null : data.places;
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Appeal a moderator removal once (rules live in appeal_moderation). */
export async function appealRemoval(form: FormData): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled) redirect(`/${locale}`);
  const id = String(form.get("id") ?? "");
  const body = String(form.get("body") ?? "")
    .trim()
    .slice(0, 1000);
  if (!UUID.test(id) || body.length < 10)
    redirect(`/${locale}/account?error=appeal#notices`);
  const supabase = await createClient();
  const { error } = await supabase.rpc("appeal_moderation", {
    p_action_id: id,
    p_body: body,
  });
  redirect(
    `/${locale}/account?${error ? "error=appeal" : "saved=appeal"}#notices`,
  );
}
