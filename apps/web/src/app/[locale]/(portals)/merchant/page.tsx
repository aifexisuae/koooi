import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { applyShop, joinShop } from "./actions";
import { Check, Field, MerchantFrame, card, field, primaryButton } from "./frame";
import { MerchantWireframe } from "./wireframe-view";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantPortal.title };
}

/**
 * Merchant portal home (FR-10): my shops, apply to list a shop, join one
 * with an invite code. Without sign-in configured, the wireframe shows.
 */
export default async function MerchantHome({ searchParams }: PageProps<"/[locale]/merchant">) {
  if (!authEnabled) return <MerchantWireframe />;
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantPortal.title}</h1>}>
        <Home searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Home({ searchParams }: { searchParams: PageProps<"/[locale]/merchant">["searchParams"] }) {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.merchantPortal;
  await requireUser(locale);
  const supabase = await createClient();
  const [{ data: shops }, { data: regions }] = await Promise.all([
    supabase.rpc("my_shops"),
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

      <section aria-labelledby="shops-t" className="flex flex-col gap-3">
        <h2 id="shops-t" className="text-xl font-extrabold">
          {m.myShops}
        </h2>
        {(shops ?? []).length === 0 ? (
          <p className="text-muted">{m.noShops}</p>
        ) : (
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {(shops ?? []).map((s) => (
              <li key={s.id} className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/merchant/${s.id}`}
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
        <form action={joinShop} className={`${card} sm:flex-row sm:items-end`}>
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
        <form action={applyShop} className={card}>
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
            <Field label={m.address}>
              <input name="address" required minLength={5} maxLength={300} className={field} />
            </Field>
            <Field label={m.phone}>
              <input name="phone" type="tel" maxLength={20} pattern="\+?[0-9 ]{6,20}" className={field} dir="ltr" />
            </Field>
            <Field label={m.hours}>
              <input name="hours" maxLength={200} className={field} />
            </Field>
            <div className="flex flex-wrap gap-4">
              <Check name="pickup" label={m.pickup} defaultChecked />
              <Check name="delivery" label={m.delivery} />
            </div>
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
