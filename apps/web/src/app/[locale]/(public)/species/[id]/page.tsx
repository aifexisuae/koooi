import type { Metadata } from "next";
import { notFound } from "next/navigation";

import { Card, PrototypeNotice, SectionTitle } from "@/components/ui";
import { locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { loadCatalogue, loadFish } from "@/lib/species-catalogue";

import { FishTile } from "../fish-tile";

export async function generateStaticParams() {
  return (await loadCatalogue("en")).map((s) => ({ id: s.slug }));
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/species/[id]">): Promise<Metadata> {
  const { id } = await params;
  const locale = await getLocale();
  const s = await loadFish(id, locale);
  if (!s) return {};
  const malayalam = s.malayalam && locale !== "ml" ? `, ${s.malayalam}` : "";
  return {
    title: `${s.common} (${s.scientific}${malayalam})`,
    description: s.description ?? `${s.common} · ${s.scientific}`,
    alternates: {
      canonical: `/${locale}/species/${s.slug}`,
      languages: Object.fromEntries(
        locales.map((l) => [l, `/${l}/species/${s.slug}`]),
      ),
    },
  };
}

/** One public species page: names in every language, habitat and status. */
export default async function SpeciesDetail({
  params,
}: PageProps<"/[locale]/species/[id]">) {
  const { id } = await params;
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.speciesPage;
  const s = await loadFish(id, locale);
  if (!s) notFound();
  const status = (key: string | null) =>
    key ? ((p as Record<string, string>)[`status_${key}`] ?? key) : null;
  const origin = (key: string | null) =>
    key ? ((p as Record<string, string>)[`origin_${key}`] ?? key) : null;
  const otherNames = locales.filter((l) => l !== locale && s.names[l]);

  return (
    <article className="flex flex-col gap-4">
      <FishTile colour={s.colour} size="lg" />
      <header>
        <h1 className="text-3xl font-bold">{s.common}</h1>
        <p lang="la" className="text-lg italic text-muted">
          {s.scientific}
        </p>
      </header>
      {s.sample && <PrototypeNotice t={t} />}
      {s.releaseAdvised && (
        <p
          role="note"
          className="rounded-lg border border-sun-200 bg-sun-200/40 p-3 font-semibold"
        >
          {p.releaseAdvised}
        </p>
      )}
      {s.description && <p>{s.description}</p>}
      <dl className="grid gap-3 sm:grid-cols-3">
        <Card>
          <dt className="text-sm text-muted">{p.habitat}</dt>
          <dd className="text-lg">{t.habitat[s.habitat]}</dd>
        </Card>
        {s.origin && (
          <Card>
            <dt className="text-sm text-muted">{p.originLabel}</dt>
            <dd className="text-lg">{origin(s.origin)}</dd>
          </Card>
        )}
        {s.conservation && (
          <Card>
            <dt className="text-sm text-muted">{p.conservationLabel}</dt>
            <dd className="text-lg">{status(s.conservation)}</dd>
          </Card>
        )}
      </dl>
      {(otherNames.length > 0 || s.aliases.length > 0) && (
        <>
          <SectionTitle>{p.namesTitle}</SectionTitle>
          <dl className="grid gap-2 sm:grid-cols-2">
            {otherNames.map((l) => (
              <div key={l}>
                <dt className="text-sm text-muted">
                  {(p as Record<string, string>)[`language_${l}`]}
                </dt>
                <dd
                  lang={l}
                  dir={l === "ar" ? "rtl" : undefined}
                  className="text-lg"
                >
                  {s.names[l]}
                </dd>
              </div>
            ))}
            {s.aliases.length > 0 && (
              <div>
                <dt className="text-sm text-muted">{p.otherNames}</dt>
                <dd>{s.aliases.join(", ")}</dd>
              </div>
            )}
          </dl>
        </>
      )}
      <p className="mt-4 rounded-lg bg-blue-100 p-3">{p.idInApp}</p>
    </article>
  );
}
