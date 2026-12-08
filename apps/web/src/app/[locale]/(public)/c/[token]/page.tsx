import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages, type Messages } from "@/i18n/messages";

import { loadSharedCatch, type SharedCatch } from "./shared";

// Tokens are unknown at build time, so this route renders per request.
export const instant = false;

// Shared links are personal: keep them out of search results.
export async function generateMetadata({
  params,
}: PageProps<"/[locale]/c/[token]">): Promise<Metadata> {
  const { token } = await params;
  const locale = await getLocale();
  const t = await getMessages();
  const c = await loadSharedCatch(token, locale);
  const title = c
    ? t.sharePage.title.replace(
        "{species}",
        c.common_name ?? t.sharePage.fallbackSpecies,
      )
    : t.sharePage.gone;
  return {
    title,
    description: c?.district ? `${c.district} · ${c.caught_on}` : undefined,
    robots: { index: false, follow: false },
    openGraph: { title },
  };
}

/** Public card for one shared catch (FR-07): no location beyond the district. */
export default async function SharedCatchPage({
  params,
}: PageProps<"/[locale]/c/[token]">) {
  const t = await getMessages();
  return (
    <Suspense fallback={<p>{t.sharePage.fallbackSpecies}</p>}>
      <Card params={params} t={t} />
    </Suspense>
  );
}

async function Card({
  params,
  t,
}: {
  params: PageProps<"/[locale]/c/[token]">["params"];
  t: Messages;
}) {
  const { token } = await params;
  const locale = await getLocale();
  const c = await loadSharedCatch(token, locale);
  const s = t.sharePage;
  if (!c) {
    return (
      <section className="flex flex-col gap-2">
        <h1 className="text-2xl font-bold">{s.gone}</h1>
        <p>{s.goneBody}</p>
        <Link href={`/${locale}`} className="min-h-11 font-semibold underline">
          {s.cta}
        </Link>
      </section>
    );
  }
  return <SharedCard c={c} t={t} locale={locale} />;
}

function SharedCard({
  c,
  t,
  locale,
}: {
  c: SharedCatch;
  t: Messages;
  locale: string;
}) {
  const s = t.sharePage;
  const num = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 2,
    numberingSystem: "latn",
  });
  const day = new Intl.DateTimeFormat(locale, {
    dateStyle: "long",
    timeZone: "UTC",
    numberingSystem: "latn",
  }).format(new Date(`${c.caught_on}T00:00:00Z`));
  const name = c.common_name ?? s.fallbackSpecies;
  return (
    <article className="flex max-w-xl flex-col gap-4 rounded-card border border-neutral-100 bg-surface p-5">
      <header>
        <h1 className="text-3xl font-bold">{name}</h1>
        {c.local_name && c.local_name !== name && (
          <p lang="ml" className="text-lg">
            {c.local_name}
          </p>
        )}
        {c.scientific_name && (
          <p lang="la" className="italic opacity-75">
            {c.scientific_name}
          </p>
        )}
      </header>
      <dl className="grid grid-cols-2 gap-3">
        <div>
          <dt className="text-sm opacity-75">{s.caughtOn}</dt>
          <dd className="font-semibold">{day}</dd>
        </div>
        {c.district && (
          <div>
            <dt className="text-sm opacity-75">{s.district}</dt>
            <dd className="font-semibold">{c.district}</dd>
          </div>
        )}
        {c.weight_g && (
          <div>
            <dt className="text-sm opacity-75">{s.weight}</dt>
            <dd className="font-semibold">
              {num.format(c.weight_g / 1000)} kg
            </dd>
          </div>
        )}
        {c.length_mm && (
          <div>
            <dt className="text-sm opacity-75">{s.length}</dt>
            <dd className="font-semibold">{num.format(c.length_mm / 10)} cm</dd>
          </div>
        )}
      </dl>
      {c.released && <p className="font-semibold">{s.released}</p>}
      <p className="text-sm opacity-75">{s.privacy}</p>
      <Link href={`/${locale}`} className="min-h-11 font-semibold underline">
        {s.cta}
      </Link>
    </article>
  );
}
