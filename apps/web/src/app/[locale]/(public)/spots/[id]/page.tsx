import type { Metadata } from "next";
import { notFound } from "next/navigation";

import {
  Card,
  SampleBadge,
  SectionTitle,
  SpeciesNames,
  SpeciesTile,
} from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { catches, speciesById, spotById, spots, tx } from "@/prototype/data";
import { fmtDate, fmtNumber } from "@/prototype/format";

export function generateStaticParams() {
  return spots.map((s) => ({ id: s.id }));
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/spots/[id]">): Promise<Metadata> {
  const { id } = await params;
  const locale = await getLocale();
  const spot = spotById(id);
  return spot ? { title: tx(locale, spot.name) } : {};
}

/** Public place page: locality-level details and public catches only. */
export default async function SpotPage({
  params,
}: PageProps<"/[locale]/spots/[id]">) {
  const { id } = await params;
  const locale = await getLocale();
  const t = await getMessages();
  const spot = spotById(id);
  if (!spot) notFound();
  const here = catches.filter((c) => c.spotId === spot.id);
  return (
    <article className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{tx(locale, spot.name)}</h1>
        <p className="mt-1 flex flex-wrap items-center gap-2 text-muted">
          {tx(locale, spot.district)} · {t.water[spot.water]}{" "}
          <SampleBadge t={t} />
        </p>
      </header>
      <p className="rounded-lg bg-blue-100 p-3">{t.spots.localityNote}</p>
      <dl className="grid gap-3 sm:grid-cols-3">
        <Card>
          <dt className="text-sm text-muted">{t.spots.access}</dt>
          <dd>{tx(locale, spot.access)}</dd>
        </Card>
        <Card>
          <dt className="text-sm text-muted">{t.spots.water}</dt>
          <dd>{t.water[spot.water]}</dd>
        </Card>
        <Card>
          <dt className="text-sm text-muted">{t.spots.district}</dt>
          <dd>{tx(locale, spot.district)}</dd>
        </Card>
      </dl>
      {spot.shop && <p>🏪 {t.spots.shopNearby}</p>}
      <SectionTitle>{t.spots.catchesHere}</SectionTitle>
      {here.length === 0 && <p>{t.spots.noCatches}</p>}
      <ul className="flex flex-col gap-3">
        {here.map((c) => {
          const sp = speciesById(c.speciesId)!;
          return (
            <li key={c.id}>
              <Card className="flex items-center gap-3">
                <SpeciesTile species={sp} />
                <SpeciesNames species={sp} locale={locale} />
                <div className="ms-auto text-end text-sm">
                  <div>{fmtDate(locale, c.caughtAt)}</div>
                  <div>
                    <bdi dir="ltr">{fmtNumber(locale, c.weightKg)} kg</bdi>
                  </div>
                  {c.released && (
                    <div className="text-success">{t.spots.released}</div>
                  )}
                </div>
              </Card>
            </li>
          );
        })}
      </ul>
      <p className="text-muted">{t.spots.openInApp}</p>
    </article>
  );
}
