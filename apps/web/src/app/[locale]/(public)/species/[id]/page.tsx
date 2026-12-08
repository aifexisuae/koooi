import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";

import { Card, SampleBadge, SectionTitle, SpeciesTile } from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { catches, species, speciesById, spotById, tx } from "@/prototype/data";

export function generateStaticParams() {
  return species.map((s) => ({ id: s.id }));
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/species/[id]">): Promise<Metadata> {
  const { id } = await params;
  const locale = await getLocale();
  const s = speciesById(id);
  return s
    ? { title: `${tx(locale, s.common)} (${s.malayalam}, ${s.scientific})` }
    : {};
}

export default async function SpeciesDetail({
  params,
}: PageProps<"/[locale]/species/[id]">) {
  const { id } = await params;
  const locale = await getLocale();
  const t = await getMessages();
  const s = speciesById(id);
  if (!s) notFound();
  const where = [
    ...new Set(catches.filter((c) => c.speciesId === s.id).map((c) => c.spotId)),
  ].map((spotId) => spotById(spotId)!);
  return (
    <article className="flex flex-col gap-4">
      <SpeciesTile species={s} size="lg" />
      <header>
        <h1 className="text-3xl font-bold">{tx(locale, s.common)}</h1>
        <SampleBadge t={t} />
      </header>
      <dl className="grid gap-3 sm:grid-cols-3">
        <Card>
          <dt className="text-sm text-muted">{t.speciesPage.malayalam}</dt>
          <dd lang="ml" className="text-lg">
            {s.malayalam}
          </dd>
        </Card>
        <Card>
          <dt className="text-sm text-muted">{t.speciesPage.scientific}</dt>
          <dd lang="la" className="text-lg italic">
            {s.scientific}
          </dd>
        </Card>
        <Card>
          <dt className="text-sm text-muted">{t.speciesPage.habitat}</dt>
          <dd className="text-lg">{t.habitat[s.habitat]}</dd>
        </Card>
      </dl>
      {where.length > 0 && (
        <>
          <SectionTitle>{t.speciesPage.whereCaught}</SectionTitle>
          <ul className="flex flex-wrap gap-2">
            {where.map((spot) => (
              <li key={spot.id}>
                <Link
                  href={`/${locale}/spots/${spot.id}`}
                  className="inline-flex min-h-12 items-center rounded-full border border-line px-4 hover:border-primary"
                >
                  {tx(locale, spot.name)}
                </Link>
              </li>
            ))}
          </ul>
        </>
      )}
      <p className="mt-4 rounded-lg bg-blue-100 p-3">{t.speciesPage.idInApp}</p>
    </article>
  );
}
