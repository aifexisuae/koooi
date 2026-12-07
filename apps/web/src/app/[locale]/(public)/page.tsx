import Link from "next/link";

import { MoonCard } from "@/components/moon-card";
import {
  Card,
  PrototypeNotice,
  SampleBadge,
  SectionTitle,
  SpeciesNames,
  SpeciesTile,
} from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import {
  advisory,
  catches,
  offers,
  shopById,
  speciesById,
  spotById,
  spots,
  tx,
} from "@/prototype/data";
import { fill, fmtDate, fmtNumber } from "@/prototype/format";

/** Customer web Today (FR-04 public view) with sample data. */
export default async function Home() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.today.title}</h1>
        <p className="mt-1 text-muted">{t.today.intro}</p>
      </header>
      <PrototypeNotice t={t} />

      <aside
        aria-label={t.today.advisory}
        className="rounded-lg border-s-4 border-warning bg-[#FFF4E0] p-3"
      >
        <p className="flex flex-wrap items-center gap-2 font-bold text-warning">
          <span aria-hidden="true">⚠️</span>
          {t.today.advisory} <SampleBadge t={t} />
        </p>
        <p className="mt-1">{tx(locale, advisory)}</p>
      </aside>

      <div className="grid gap-4 md:grid-cols-3">
        <MoonCard locale={locale} t={{ today: t.today, moon: t.moon }} />
        <Card>
          <h2 className="flex flex-wrap items-center justify-between gap-2 text-lg font-bold">
            <span>
              <span aria-hidden="true">⛅ </span>
              {t.today.weather}
            </span>
            <SampleBadge t={t} />
          </h2>
          <p className="mt-2">{t.today.weatherBody}</p>
        </Card>
        <Card>
          <h2 className="flex flex-wrap items-center justify-between gap-2 text-lg font-bold">
            <span>
              <span aria-hidden="true">🌊 </span>
              {t.today.tides}
            </span>
            <SampleBadge t={t} />
          </h2>
          <p className="mt-2">{t.today.tidesBody}</p>
        </Card>
      </div>

      <SectionTitle href={`/${locale}/spots`} linkText={t.today.seeAll}>
        {t.today.places}
      </SectionTitle>
      <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
        {spots.slice(0, 3).map((s) => (
          <li key={s.id}>
            <Link
              href={`/${locale}/spots/${s.id}`}
              className="block rounded-card border border-neutral-100 bg-surface p-4 hover:border-primary"
            >
              <div className="font-semibold">{tx(locale, s.name)}</div>
              <div className="text-sm text-muted">
                {tx(locale, s.district)} · {t.water[s.water]}
              </div>
            </Link>
          </li>
        ))}
      </ul>

      <SectionTitle href={`/${locale}/community`} linkText={t.today.seeAll}>
        {t.today.recentCatches}
      </SectionTitle>
      <ul className="grid gap-3 sm:grid-cols-2">
        {catches.slice(0, 4).map((c) => {
          const sp = speciesById(c.speciesId)!;
          const spot = spotById(c.spotId)!;
          return (
            <li key={c.id}>
              <Card className="flex items-center gap-3">
                <SpeciesTile species={sp} />
                <SpeciesNames species={sp} locale={locale} />
                <div className="ms-auto text-end text-sm">
                  <div>{fmtDate(locale, c.caughtAt)}</div>
                  <div>{tx(locale, spot.district)}</div>
                  <div>
                    <bdi dir="ltr">{fmtNumber(locale, c.weightKg)} kg</bdi>
                  </div>
                </div>
              </Card>
            </li>
          );
        })}
      </ul>

      <SectionTitle href={`/${locale}/shops`} linkText={t.today.seeAll}>
        {t.today.offers}
      </SectionTitle>
      <ul className="grid gap-3 sm:grid-cols-2">
        {offers.map((o) => (
          <li key={o.id}>
            <Card>
              <div className="font-semibold">{tx(locale, o.title)}</div>
              <div className="text-sm">{tx(locale, shopById(o.shopId)!.name)}</div>
              <div className="text-xs text-muted">
                {fill(t.shopsPage.validUntil, {
                  date: fmtDate(locale, o.validUntil),
                })}
              </div>
            </Card>
          </li>
        ))}
      </ul>
    </div>
  );
}
