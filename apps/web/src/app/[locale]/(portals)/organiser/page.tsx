import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { Field, MerchantFrame, card, field, primaryButton } from "../merchant/frame";

import { applyClub, joinClub } from "./actions";
import { OrganiserWireframe } from "./wireframe-view";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.organiserPortal.title };
}

/**
 * Club organiser portal home (FR-09): my clubs, register a club, join one
 * as organiser with an invite code. Without sign-in configured, the
 * wireframe shows.
 */
export default async function OrganiserHome({ searchParams }: PageProps<"/[locale]/organiser">) {
  if (!authEnabled) return <OrganiserWireframe />;
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.organiserPortal.title}</h1>}>
        <Home searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Home({ searchParams }: { searchParams: PageProps<"/[locale]/organiser">["searchParams"] }) {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.organiserPortal;
  await requireUser(locale);
  const supabase = await createClient();
  const [{ data: clubs }, { data: regions }] = await Promise.all([
    supabase.rpc("my_clubs"),
    supabase.rpc("list_regions", { p_locale: locale }),
  ]);
  const districts = (regions ?? []).filter((r) => r.level === "district");
  const { error } = await searchParams;
  const states = m.states as Record<string, string>;
  const roles = m.roles as Record<string, string>;

  return (
    <div className="flex flex-col gap-6">
      <header>
        <h1 className="text-3xl font-extrabold">{m.title}</h1>
        <p className="mt-1 text-muted">{m.intro}</p>
      </header>

      <section aria-labelledby="clubs-t" className="flex flex-col gap-3">
        <h2 id="clubs-t" className="text-xl font-extrabold">
          {m.myClubs}
        </h2>
        {(clubs ?? []).length === 0 ? (
          <p className="text-muted">{m.noClubs}</p>
        ) : (
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {(clubs ?? []).map((s) => (
              <li key={s.id} className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/organiser/${s.id}`}
                  className="flex flex-wrap items-center justify-between gap-2 px-4 py-3 hover:bg-neutral-50"
                >
                  <span className="font-semibold">{s.name}</span>
                  <span className="text-sm text-muted">
                    {roles[s.role] ?? s.role} · {states[s.state] ?? s.state}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>

      <section id="join" aria-labelledby="join-t" className="flex flex-col gap-3">
        <h2 id="join-t" className="text-xl font-extrabold">
          {m.joinTitle}
        </h2>
        {error === "invite" && (
          <p role="alert" className="font-semibold text-danger">
            {m.inviteError}
          </p>
        )}
        <form action={joinClub} className={`${card} sm:flex-row sm:items-end`}>
          <input type="hidden" name="locale" value={locale} />
          <Field label={m.inviteCode}>
            <input name="code" required minLength={6} maxLength={20} autoComplete="off" className={`${field} uppercase`} />
          </Field>
          <button type="submit" className={primaryButton}>
            {m.join}
          </button>
        </form>
        <p className="text-sm text-muted">{m.joinIntro}</p>
      </section>

      <section id="apply" aria-labelledby="apply-t" className="flex flex-col gap-3">
        <h2 id="apply-t" className="text-xl font-extrabold">
          {m.applyTitle}
        </h2>
        <p className="text-muted">{m.applyIntro}</p>
        {(error === "form" || error === "limit") && (
          <p role="alert" className="font-semibold text-danger">
            {error === "limit" ? m.limit : m.formError}
          </p>
        )}
        <form action={applyClub} className={card}>
          <input type="hidden" name="locale" value={locale} />
          <div className="grid gap-3 md:grid-cols-2">
            <Field label={m.name}>
              <input name="name" required minLength={2} maxLength={80} className={field} />
            </Field>
            <Field label={m.district}>
              <select name="district" required defaultValue="" className={field}>
                <option value="" disabled>
                  —
                </option>
                {districts.map((d) => (
                  <option key={d.code} value={d.code}>
                    {d.name}
                  </option>
                ))}
              </select>
            </Field>
            <Field label={m.contact}>
              <input name="contact" maxLength={200} className={field} />
            </Field>
          </div>
          <Field label={m.about}>
            <textarea name="about" maxLength={1000} rows={3} className={field} />
          </Field>
          <Field label={m.evidence}>
            <textarea name="evidence" maxLength={1000} rows={3} className={field} />
          </Field>
          <button type="submit" className={primaryButton}>
            {m.apply}
          </button>
        </form>
      </section>
    </div>
  );
}
