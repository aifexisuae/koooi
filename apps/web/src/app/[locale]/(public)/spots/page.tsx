import type { Metadata } from "next";
import Link from "next/link";

import { KeralaMap } from "@/components/kerala-map";
import { PrototypeNotice } from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { spots, tx } from "@/prototype/data";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.spots.title, description: t.spots.intro };
}

/** Public places (FR-02). Private spots never appear on the web (FR-03). */
export default async function SpotsPage() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.spots.title}</h1>
        <p className="mt-1 text-muted">{t.spots.intro}</p>
      </header>
      <PrototypeNotice t={t} />
      <div className="grid gap-6 md:grid-cols-[1fr_2fr]">
        <figure>
          <KeralaMap spots={spots} locale={locale} label={t.spots.mapLabel} />
          <figcaption className="mt-2 text-center text-xs text-muted">
            {t.spots.mapNote}
          </figcaption>
        </figure>
        <ul className="flex flex-col gap-3">
          {spots.map((s) => (
            <li key={s.id}>
              <Link
                href={`/${locale}/spots/${s.id}`}
                className="block rounded-card border border-neutral-100 bg-surface p-4 hover:border-primary"
              >
                <div className="font-semibold">{tx(locale, s.name)}</div>
                <div className="text-sm text-muted">
                  {tx(locale, s.district)} · {t.water[s.water]}
                  {s.shop ? ` · ${t.spots.shopNearby}` : ""}
                </div>
              </Link>
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}
