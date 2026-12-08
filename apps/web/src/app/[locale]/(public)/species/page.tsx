import type { Metadata } from "next";
import Link from "next/link";

import { PrototypeNotice } from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { loadCatalogue } from "@/lib/species-catalogue";

import { FishTile } from "./fish-tile";

export async function generateMetadata(): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getMessages();
  return {
    title: t.speciesPage.title,
    description: t.speciesPage.intro,
    alternates: {
      canonical: `/${locale}/species`,
      languages: {
        ml: "/ml/species",
        en: "/en/species",
        hi: "/hi/species",
        ar: "/ar/species",
      },
    },
  };
}

/** Public species catalogue (SEO pages): approved species from the backend. */
export default async function SpeciesPage() {
  const locale = await getLocale();
  const t = await getMessages();
  const fish = await loadCatalogue(locale);
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.speciesPage.title}</h1>
        <p className="mt-1 text-muted">{t.speciesPage.intro}</p>
      </header>
      {fish[0]?.sample && <PrototypeNotice t={t} />}
      <ul className="grid gap-3 sm:grid-cols-2">
        {fish.map((s) => (
          <li key={s.slug}>
            <Link
              href={`/${locale}/species/${s.slug}`}
              className="flex items-center gap-3 rounded-card border border-neutral-100 bg-surface p-3 hover:border-primary"
            >
              <FishTile colour={s.colour} />
              <div className="min-w-0">
                <div className="font-semibold">{s.common}</div>
                <div className="text-sm text-muted">
                  {s.malayalam && locale !== "ml" && (
                    <>
                      <span lang="ml">{s.malayalam}</span> ·{" "}
                    </>
                  )}
                  <i lang="la">{s.scientific}</i>
                </div>
              </div>
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
