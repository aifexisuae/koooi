import Link from "next/link";

import { HeroWave, Icon, IconTile } from "@/components/brand";
import { MoonCard } from "@/components/moon-card";
import { WeekForecast } from "@/components/week-forecast";
import {
  Card,
  PrototypeNotice,
  SampleBadge,
  SectionTitle,
  SpeciesNames,
  SpeciesTile,
} from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { defaultForecastPoint, loadWeek } from "@/lib/conditions";
import { loadRegulations } from "@/lib/regulations";
import { authEnabled } from "@/lib/supabase/config";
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
  const week = await loadWeek(defaultForecastPoint.lat, defaultForecastPoint.lng);
  // New rules, or a season in force, for the banner (as a guest sees them).
  const highlighted = (await loadRegulations(locale)).filter((r) => r.highlight);
  const season = highlighted.find((r) => r.category === "season" && r.in_force);
  return (
    <div className="flex flex-col gap-4">
      <header className="on-primary hero-gradient relative overflow-hidden rounded-hero px-6 pt-8 pb-14 text-on-primary md:px-10">
        <h1 className="text-3xl font-extrabold tracking-tight md:text-4xl">
          {t.today.title}
        </h1>
        <p className="mt-2 max-w-2xl text-white/85">{t.today.intro}</p>
        <HeroWave />
      </header>
      <PrototypeNotice t={t} />
      {highlighted.length > 0 && (
        <Link
          href={`/${locale}/regulations`}
          className="flex items-start gap-3 rounded-card border-[1.5px] border-sun-200 bg-sun-100 p-4 hover:brightness-105"
        >
          <Icon name="alert" className="size-6 shrink-0 text-warning" />
          <span className="flex flex-col">
            <span className="font-bold text-warning">
              {season ? t.regulationsPage.bannerInForce : t.regulationsPage.bannerNew}
            </span>
            <span className="font-semibold">{(season ?? highlighted[0]).title}</span>
            <span className="text-sm underline">{t.regulationsPage.bannerSee}</span>
          </span>
        </Link>
      )}
      {week.length > 0 && <WeekForecast week={week} locale={locale} t={t.week} />}
      {authEnabled && (
        <Link
          href={`/${locale}/checklist`}
          className="flex min-h-14 items-center justify-center gap-3 rounded-2xl bg-blue-100 px-5 font-bold text-primary hover:brightness-105"
        >
          <Icon name="check" className="size-5" />
          {t.checklistPage.start}
        </Link>
      )}

      <aside
        aria-label={t.today.advisory}
        className="flex gap-3 rounded-card border-[1.5px] border-sun-200 bg-sun-100 p-4"
      >
        <Icon name="alert" className="size-6 shrink-0 text-warning" />
        <div>
          <p className="flex flex-wrap items-center gap-2 font-bold text-warning">
            {t.today.advisory} <SampleBadge t={t} />
          </p>
          <p className="mt-1">{tx(locale, advisory)}</p>
        </div>
      </aside>

      <div className="grid gap-4 md:grid-cols-3">
        <MoonCard locale={locale} t={{ today: t.today, moon: t.moon }} />
        <Card>
          <h2 className="flex flex-wrap items-center justify-between gap-2 text-lg font-bold">
            <span className="flex items-center gap-3">
              <IconTile name="cloud" tone="sun" />
              {t.today.weather}
            </span>
            <SampleBadge t={t} />
          </h2>
          <p className="mt-2">{t.today.weatherBody}</p>
        </Card>
        <Card>
          <h2 className="flex flex-wrap items-center justify-between gap-2 text-lg font-bold">
            <span className="flex items-center gap-3">
              <IconTile name="waves" tone="aqua" />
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
              className="flex items-center gap-3 rounded-card bg-white p-4 shadow-soft hover:ring-2 hover:ring-primary"
            >
              <IconTile name="pin" tone="blue" />
              <span className="min-w-0">
                <span className="block font-semibold">{tx(locale, s.name)}</span>
                <span className="block text-sm text-muted">
                  {tx(locale, s.district)} · {t.water[s.water]}
                </span>
              </span>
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
