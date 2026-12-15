import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { AuthFrame, HeroWave, Icon, IconTile } from "@/components/brand";
import { isLocale, locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { appealRemoval, deleteAccount, signOut } from "../actions";
import { ProfileForm } from "../forms";
import { GearSection } from "./gear-section";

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
      <AuthFrame
        headline={t.auth.welcomeHeadline}
        tagline={t.auth.welcomeTagline}
      >
        <h1 className="text-2xl font-extrabold">{t.auth.unavailableTitle}</h1>
        <p className="text-muted">{t.auth.unavailableBody}</p>
      </AuthFrame>
    );
  }
  return (
    <Suspense
      fallback={<h1 className="text-2xl font-bold">{t.account.title}</h1>}
    >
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

  const [
    { data: profile },
    { data: consents },
    { data: config },
    { data: regions },
    { data: notices },
    { data: gear },
  ] = await Promise.all([
    supabase
      .from("profiles")
      .select("display_name, region_id, locale")
      .eq("id", user.id)
      .single(),
    supabase
      .from("consents")
      .select("consent_type, version")
      .is("withdrawn_at", null),
    supabase.rpc("get_config"),
    supabase.rpc("list_regions", { p_locale: locale }),
    supabase.rpc("my_moderation_notices"),
    supabase.rpc("my_gear_summary"),
  ]);

  const configValue = (key: string) =>
    config?.find((c) => c.key === key)?.value;
  const accepted = (type: string, key: string) =>
    consents?.some(
      (c) => c.consent_type === type && c.version === configValue(key),
    ) ?? false;

  const firstRun =
    !profile?.display_name ||
    !profile.region_id ||
    !accepted("terms", "legal.terms_version") ||
    !accepted("privacy", "legal.privacy_version");

  const districts = (regions ?? [])
    .filter((r) => r.level === "district")
    .map((r) => ({ id: r.id, name: r.name }));

  const { saved, error, gear: gearNotice } = await searchParams;
  const deleteError =
    error === "deleteConfirm"
      ? t.account.deleteConfirm
      : error === "deleteStaff"
        ? t.account.deleteStaff
        : error === "deleteFailed"
          ? t.account.deleteFailed
          : null;
  // Until setup is done the account only holds a default language (Google
  // sign-up sends none), so start from the one the page is in.
  const profileLocale =
    profile?.region_id && isLocale(profile.locale) ? profile.locale : locale;

  const name = profile?.display_name?.trim() ?? "";
  const districtName = districts.find((d) => d.id === profile?.region_id)?.name;
  const [signedBefore, signedAfter] = t.account.signedInAs.split("{email}");

  return (
    <>
      <section className="on-primary hero-gradient relative overflow-hidden rounded-hero px-6 pt-8 pb-14 text-on-primary md:px-10">
        <div className="flex items-center gap-4">
          <span
            aria-hidden="true"
            className="grid size-18 shrink-0 place-items-center rounded-3xl border-4 border-white/30 bg-accent text-3xl font-extrabold text-foreground"
          >
            {name ? (
              name.charAt(0).toUpperCase()
            ) : (
              <Icon name="user" className="size-8" />
            )}
          </span>
          <div className="min-w-0">
            <h1 className="truncate text-3xl font-extrabold tracking-tight">
              {firstRun ? t.account.setupTitle : name || t.account.title}
            </h1>
            <p className="mt-1 flex flex-wrap items-center gap-x-4 gap-y-1 text-white/85">
              {districtName && (
                <span className="inline-flex items-center gap-1">
                  <Icon name="pin" className="size-4" />
                  {districtName}
                </span>
              )}
              <span className="inline-flex items-center gap-1">
                <Icon name="lock" className="size-4" />
                {t.account.privateBadge}
              </span>
            </p>
          </div>
        </div>
        <HeroWave />
      </section>

      <div className="-mt-12 grid gap-6 px-2 md:grid-cols-[300px_1fr] md:px-6">
        <section className="order-2 flex flex-col gap-3 md:order-1">
          <h2 className="px-2 text-sm font-bold text-muted">
            {t.account.moreHeading}
          </h2>
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {!firstRun && (
              <li>
                <Link
                  href={`/${locale}/diary`}
                  className="flex min-h-16 items-center gap-4 px-4 py-3 font-semibold hover:bg-neutral-50"
                >
                  <IconTile name="book" tone="leaf" />
                  <span className="flex-1">{t.diaryPage.link}</span>
                  <Icon
                    name="chevron"
                    flip
                    className="size-5 text-neutral-300"
                  />
                </Link>
              </li>
            )}
            {!firstRun && (
              <li className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/notifications`}
                  className="flex min-h-16 items-center gap-4 px-4 py-3 font-semibold hover:bg-neutral-50"
                >
                  <IconTile name="bell" tone="sun" />
                  <span className="flex-1">{t.notificationsPage.link}</span>
                  <Icon name="chevron" flip className="size-5 text-neutral-300" />
                </Link>
              </li>
            )}
            {!firstRun && (
              <li className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/my-offers`}
                  className="flex min-h-16 items-center gap-4 px-4 py-3 font-semibold hover:bg-neutral-50"
                >
                  <IconTile name="check" tone="sun" />
                  <span className="flex-1">{t.shopsPage.myClaims}</span>
                  <Icon name="chevron" flip className="size-5 text-neutral-300" />
                </Link>
              </li>
            )}
            {!firstRun && (
              <li className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/checklist`}
                  className="flex min-h-16 items-center gap-4 px-4 py-3 font-semibold hover:bg-neutral-50"
                >
                  <IconTile name="check" tone="leaf" />
                  <span className="flex-1">{t.checklistPage.link}</span>
                  <Icon name="chevron" flip className="size-5 text-neutral-300" />
                </Link>
              </li>
            )}
            {!firstRun && (
              <li className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/support`}
                  className="flex min-h-16 items-center gap-4 px-4 py-3 font-semibold hover:bg-neutral-50"
                >
                  <IconTile name="user" tone="aqua" />
                  <span className="flex-1">{t.supportPage.link}</span>
                  <Icon name="chevron" flip className="size-5 text-neutral-300" />
                </Link>
              </li>
            )}
            <li className="border-t border-neutral-100 first:border-t-0">
              <Link
                href={`/${locale}/settings`}
                className="flex min-h-16 items-center gap-4 px-4 py-3 font-semibold hover:bg-neutral-50"
              >
                <IconTile name="palette" tone="slate" />
                <span className="flex-1">{t.account.colourTheme}</span>
                <Icon name="chevron" flip className="size-5 text-neutral-300" />
              </Link>
            </li>
            <li className="border-t border-neutral-100">
              <form action={signOut}>
                <input type="hidden" name="locale" value={locale} />
                <button
                  type="submit"
                  className="flex min-h-16 w-full items-center gap-4 px-4 py-3 text-start hover:bg-neutral-50"
                >
                  <IconTile name="logout" tone="coral" />
                  <span className="flex-1">
                    <span className="block font-semibold text-danger">
                      {t.account.signOut}
                    </span>
                    {user.email && (
                      <span className="block text-sm text-muted">
                        {signedBefore}
                        <bdi dir="ltr">{user.email}</bdi>
                        {signedAfter}
                      </span>
                    )}
                  </span>
                </button>
              </form>
            </li>
          </ul>
        </section>

        <section className="order-1 rounded-card bg-white p-6 shadow-soft md:order-2 md:p-8">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="text-xl font-extrabold">
              {t.account.profileHeading}
            </h2>
            {saved === "1" && !firstRun && (
              <p
                role="status"
                className="inline-flex items-center gap-1 rounded-full bg-leaf-100 px-3 py-1 text-sm font-semibold text-success"
              >
                <Icon name="check" className="size-4" />
                {t.account.saved}
              </p>
            )}
          </div>
          <p className="mt-1 mb-6 text-muted">
            {firstRun ? t.account.setupIntro : t.account.privateNote}
          </p>
          <ProfileForm
            locale={locale}
            t={t.account}
            errors={t.auth.errors}
            languages={
              Object.fromEntries(
                locales.map((l) => [l, t.languages[l]]),
              ) as Record<(typeof locales)[number], string>
            }
            regions={districts}
            initial={{
              displayName: profile?.display_name ?? "",
              regionId: profile?.region_id ?? "",
              locale: profileLocale,
            }}
            firstRun={firstRun}
            askAdult={
              configValue("onboarding.require_adult_confirmation") === true
            }
          />
          {(notices ?? []).length > 0 && (
            <section
              id="notices"
              aria-labelledby="notices-t"
              className="mt-8 flex flex-col gap-3 border-t border-neutral-100 pt-6"
            >
              <h2 id="notices-t" className="text-xl font-extrabold">
                {t.account.noticesTitle}
              </h2>
              <p className="text-muted">{t.account.noticesIntro}</p>
              {saved === "appeal" && (
                <p role="status" className="font-semibold text-success">
                  {t.account.appealSent}
                </p>
              )}
              {error === "appeal" && (
                <p role="alert" className="font-semibold text-danger">
                  {t.account.appealFailed}
                </p>
              )}
              <ul className="flex flex-col gap-3">
                {(notices ?? []).map((n) => (
                  <li
                    key={n.action_id}
                    className="rounded-2xl border-[1.5px] border-line bg-white p-4"
                  >
                    {n.excerpt && <p className="line-clamp-3">{n.excerpt}</p>}
                    <p className="mt-1 text-sm text-muted">
                      {t.account.noticeReason.replace("{reason}", n.reason)}
                    </p>
                    {n.appeal_state && (
                      <p className="mt-2 text-sm font-semibold">
                        {n.appeal_state === "open"
                          ? t.account.appealOpen
                          : n.appeal_state === "upheld"
                            ? t.account.appealUpheld
                            : t.account.appealOverturned}
                      </p>
                    )}
                    {n.can_appeal && (
                      <form
                        action={appealRemoval}
                        className="mt-3 flex flex-col gap-2"
                      >
                        <input type="hidden" name="locale" value={locale} />
                        <input type="hidden" name="id" value={n.action_id} />
                        <label className="flex flex-col gap-2">
                          <span className="text-sm font-semibold text-muted">
                            {t.account.appealLabel}
                          </span>
                          <textarea
                            name="body"
                            required
                            minLength={10}
                            maxLength={1000}
                            rows={3}
                            className="w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary"
                          />
                        </label>
                        <button
                          type="submit"
                          className="min-h-13 rounded-2xl bg-primary px-4 py-3 font-bold text-on-primary hover:brightness-110"
                        >
                          {t.account.appealButton}
                        </button>
                      </form>
                    )}
                  </li>
                ))}
              </ul>
            </section>
          )}
          {!firstRun && (
            <GearSection
              locale={locale}
              t={t.gearPage}
              rows={gear ?? []}
              notice={
                gearNotice === "saved" || gearNotice === "error"
                  ? gearNotice
                  : undefined
              }
            />
          )}
          {!firstRun && (
            <section
              id="my-data"
              aria-labelledby="my-data-t"
              className="mt-8 flex flex-col gap-3 border-t border-neutral-100 pt-6"
            >
              <h2 id="my-data-t" className="text-xl font-extrabold">
                {t.account.myDataTitle}
              </h2>
              <p className="text-muted">{t.account.myDataIntro}</p>
              {deleteError && (
                <p
                  role="alert"
                  className="inline-flex items-center gap-2 font-semibold text-danger"
                >
                  <Icon name="alert" className="size-5" />
                  {deleteError}
                </p>
              )}
              <a
                href="/api/my-data"
                download
                className="min-h-13 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-center font-bold hover:border-primary"
              >
                {t.account.download}
              </a>
              <form
                action={deleteAccount}
                className="flex flex-col gap-3 rounded-2xl border-[1.5px] border-danger/40 bg-coral-100/40 p-4"
              >
                <input type="hidden" name="locale" value={locale} />
                <h3 className="font-bold text-danger">
                  {t.account.deleteTitle}
                </h3>
                <p className="text-sm">{t.account.deleteWarning}</p>
                <label className="flex flex-col gap-2">
                  <span className="text-sm font-semibold text-muted">
                    {t.account.deleteConfirmLabel}
                  </span>
                  <input
                    name="confirm"
                    required
                    autoComplete="off"
                    dir="ltr"
                    className="min-h-13 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-danger"
                  />
                </label>
                <button
                  type="submit"
                  className="min-h-13 w-full rounded-2xl bg-danger px-4 py-3 font-bold text-white hover:brightness-110"
                >
                  {t.account.deleteButton}
                </button>
              </form>
            </section>
          )}
        </section>
      </div>
    </>
  );
}
