import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { isLocale, locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { signOut } from "../actions";
import { ProfileForm } from "../forms";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.account.title };
}

export default async function AccountPage({
  searchParams,
}: PageProps<"/[locale]/account">) {
  const t = await getMessages();
  if (!authEnabled) {
    return (
      <>
        <h1 className="text-2xl font-bold">{t.auth.unavailableTitle}</h1>
        <p>{t.auth.unavailableBody}</p>
      </>
    );
  }
  return (
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.account.title}</h1>}>
      <AccountBody searchParams={searchParams} />
    </Suspense>
  );
}

async function AccountBody({
  searchParams,
}: {
  searchParams: PageProps<"/[locale]/account">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const user = await requireUser(locale);
  const supabase = await createClient();

  const [{ data: profile }, { data: consents }, { data: config }, { data: regions }] =
    await Promise.all([
      supabase
        .from("profiles")
        .select("display_name, region_id, locale")
        .eq("id", user.id)
        .single(),
      supabase.from("consents").select("consent_type, version").is("withdrawn_at", null),
      supabase.rpc("get_config"),
      supabase.rpc("list_regions", { p_locale: locale }),
    ]);

  const configValue = (key: string) => config?.find((c) => c.key === key)?.value;
  const accepted = (type: string, key: string) =>
    consents?.some((c) => c.consent_type === type && c.version === configValue(key)) ?? false;

  const firstRun =
    !profile?.display_name ||
    !profile.region_id ||
    !accepted("terms", "legal.terms_version") ||
    !accepted("privacy", "legal.privacy_version");

  const districts = (regions ?? [])
    .filter((r) => r.level === "district")
    .map((r) => ({ id: r.id, name: r.name }));

  const { saved } = await searchParams;
  const profileLocale = profile?.locale && isLocale(profile.locale) ? profile.locale : locale;

  return (
    <>
      <h1 className="text-2xl font-bold">
        {firstRun ? t.account.setupTitle : t.account.title}
      </h1>
      {firstRun ? (
        <p>{t.account.setupIntro}</p>
      ) : (
        <p className="text-sm opacity-75">{t.account.privateNote}</p>
      )}
      {saved === "1" && !firstRun && (
        <p role="status" className="text-sm">
          {t.account.saved}
        </p>
      )}
      <ProfileForm
        locale={locale}
        t={t.account}
        errors={t.auth.errors}
        languages={Object.fromEntries(locales.map((l) => [l, t.languages[l]])) as Record<
          (typeof locales)[number],
          string
        >}
        regions={districts}
        initial={{
          displayName: profile?.display_name ?? "",
          regionId: profile?.region_id ?? "",
          locale: profileLocale,
        }}
        firstRun={firstRun}
        askAdult={configValue("onboarding.require_adult_confirmation") === true}
      />
      {!firstRun && (
        <Link
          href={`/${locale}/diary`}
          className="min-h-12 rounded border border-current/40 px-4 py-3 text-center font-semibold"
        >
          {t.diaryPage.link}
        </Link>
      )}
      {user.email && (
        <p className="text-sm">
          {t.account.signedInAs.split("{email}")[0]}
          <bdi dir="ltr">{user.email}</bdi>
          {t.account.signedInAs.split("{email}")[1]}
        </p>
      )}
      <form action={signOut}>
        <input type="hidden" name="locale" value={locale} />
        <button
          type="submit"
          className="min-h-12 w-full rounded border border-current/40 px-4 py-3 font-semibold"
        >
          {t.account.signOut}
        </button>
      </form>
    </>
  );
}
