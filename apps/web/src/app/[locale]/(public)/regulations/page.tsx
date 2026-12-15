import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { Icon } from "@/components/brand";
import { Markdown } from "@/components/markdown";
import { locales, type Locale } from "@/i18n/config";
import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { getCurrentUser } from "@/lib/auth";
import { loadRegulations, REGULATION_CATEGORIES, type Regulation } from "@/lib/regulations";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { acknowledgeRegulation } from "./actions";

export async function generateMetadata(): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getMessages();
  return {
    title: t.regulationsPage.title,
    description: t.regulationsPage.intro,
    alternates: {
      canonical: `/${locale}/regulations`,
      languages: Object.fromEntries(locales.map((l) => [l, `/${l}/regulations`])),
    },
  };
}

/** Fishing rules by category and region (S14-03). */
export default async function RegulationsPage({ searchParams }: PageProps<"/[locale]/regulations">) {
  const t = await getMessages();
  const p = t.regulationsPage;
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{p.title}</h1>
        <p className="mt-1 text-muted">{p.intro}</p>
      </header>
      <Suspense fallback={<p className="text-muted">{t.today.loading}</p>}>
        <Rules searchParams={searchParams} />
      </Suspense>
      <p className="text-sm text-muted">{p.disclaimer}</p>
    </div>
  );
}

const chip = (on: boolean) =>
  `inline-flex min-h-11 items-center rounded-full px-4 text-sm font-semibold ${
    on ? "bg-primary text-on-primary" : "bg-white shadow-soft hover:ring-2 hover:ring-primary"
  }`;

async function Rules({ searchParams }: { searchParams: PageProps<"/[locale]/regulations">["searchParams"] }) {
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.regulationsPage;
  const sp = await searchParams;
  const category = typeof sp.category === "string" ? sp.category : null;
  const region = typeof sp.region === "string" ? sp.region : null;
  const all = await loadRegulations(locale);
  // Signed-in anglers see what they already marked as seen (RLS: own rows).
  const user = await getCurrentUser();
  const seen = new Set<string>();
  if (user) {
    const { data } = await (await createClient()).from("regulation_acknowledgements").select("regulation_id");
    for (const a of data ?? []) seen.add(a.regulation_id);
  }
  const regions = new Map(all.map((r) => [r.region_code, r.region_name]));
  const shown = all.filter((r) => (!category || r.category === category) && (!region || r.region_code === region));
  const href = (c: string | null, g: string | null) => {
    const q = new URLSearchParams();
    if (c) q.set("category", c);
    if (g) q.set("region", g);
    const s = q.toString();
    return `/${locale}/regulations${s ? `?${s}` : ""}`;
  };
  const back = new URLSearchParams({ ...(category ? { category } : {}), ...(region ? { region } : {}) }).toString();

  return (
    <>
      <nav aria-label={p.filterCategory} className="flex flex-wrap gap-2">
        <Link href={href(null, region)} className={chip(!category)} aria-current={!category ? "page" : undefined}>
          {p.all}
        </Link>
        {REGULATION_CATEGORIES.map((c) => (
          <Link key={c} href={href(c, region)} className={chip(category === c)} aria-current={category === c ? "page" : undefined}>
            {p.categories[c]}
          </Link>
        ))}
      </nav>
      {regions.size > 1 && (
        <nav aria-label={p.filterRegion} className="flex flex-wrap gap-2">
          <Link href={href(category, null)} className={chip(!region)}>
            {p.allRegions}
          </Link>
          {[...regions].map(([code, name]) => (
            <Link key={code} href={href(category, code)} className={chip(region === code)}>
              {name}
            </Link>
          ))}
        </nav>
      )}
      {shown.length === 0 ? (
        <p className="text-muted">{p.empty}</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {shown.map((r) => (
            <RuleCard key={r.id} r={r} locale={locale} t={t} seen={seen.has(r.id)} signedIn={!!user} back={back} />
          ))}
        </ul>
      )}
    </>
  );
}

function RuleCard({
  r,
  locale,
  t,
  seen,
  signedIn,
  back,
}: {
  r: Regulation;
  locale: Locale;
  t: Messages;
  seen: boolean;
  signedIn: boolean;
  back: string;
}) {
  const p = t.regulationsPage;
  const date = (d: string) =>
    new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeZone: "UTC", numberingSystem: "latn" }).format(
      new Date(`${d}T00:00:00Z`),
    );
  const badge = "rounded-full px-2.5 py-0.5 text-xs font-semibold";
  return (
    <li id={`r-${r.id}`} className="rounded-card bg-white p-5 shadow-soft">
      <p className="flex flex-wrap items-center gap-2 text-sm font-semibold text-primary">
        {p.categories[r.category as keyof typeof p.categories] ?? r.category}
        {r.in_force && r.category === "season" && <span className={`${badge} bg-coral-100 text-danger`}>{p.inForce}</span>}
      </p>
      <h2 className="mt-1 text-lg font-bold">{r.title}</h2>
      <p className="mt-2 flex flex-wrap gap-2">
        <span className={`${badge} bg-neutral-100`}>{r.region_name}</span>
        {r.species_name && <span className={`${badge} bg-aqua-100`}>{r.species_name}</span>}
        <span className={`${badge} bg-neutral-100`}>
          {r.effective_until
            ? fill(p.between, { from: date(r.effective_from), until: date(r.effective_until) })
            : fill(p.from, { date: date(r.effective_from) })}
        </span>
        {r.indicative && <span className={`${badge} bg-sun-200`}>{p.indicative}</span>}
      </p>
      {r.body && <Markdown source={r.body} className="mt-3" />}
      {seen ? (
        <p className="mt-3 flex items-center gap-2 font-semibold text-success">
          <Icon name="check" className="size-5" /> {p.seen}
        </p>
      ) : (
        signedIn && (
          <form action={acknowledgeRegulation} className="mt-3">
            <input type="hidden" name="locale" value={locale} />
            <input type="hidden" name="id" value={r.id} />
            <input type="hidden" name="back" value={back} />
            <button type="submit" className="min-h-12 rounded-2xl bg-blue-100 px-5 font-bold text-primary hover:brightness-105">
              {p.gotIt}
            </button>
          </form>
        )
      )}
    </li>
  );
}
