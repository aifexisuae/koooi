import type { Metadata } from "next";
import Link from "next/link";

import { PrototypeNotice, SpeciesNames, SpeciesTile } from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { species } from "@/prototype/data";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.speciesPage.title, description: t.speciesPage.intro };
}

/** Public species catalogue (SEO pages, Phase 3 curated by admins). */
export default async function SpeciesPage() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.speciesPage.title}</h1>
        <p className="mt-1 text-muted">{t.speciesPage.intro}</p>
      </header>
      <PrototypeNotice t={t} />
      <ul className="grid gap-3 sm:grid-cols-2">
        {species.map((s) => (
          <li key={s.id}>
            <Link
              href={`/${locale}/species/${s.id}`}
              className="flex items-center gap-3 rounded-card border border-neutral-100 bg-surface p-3 hover:border-primary"
            >
              <SpeciesTile species={s} />
              <SpeciesNames species={s} locale={locale} />
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
