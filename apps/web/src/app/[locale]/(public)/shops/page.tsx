import type { Metadata } from "next";
import { Suspense } from "react";

import { Card, PrototypeNotice, SampleBadge, SectionTitle } from "@/components/ui";
import type { Locale } from "@/i18n/config";
import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { loadDirectory, shopsLive } from "@/lib/shops";
import { offers, shopById, shops, tx } from "@/prototype/data";
import { fill, fmtDate } from "@/prototype/format";

import { LiveDirectory } from "./live";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.shopsPage.title, description: t.shopsPage.intro };
}

/**
 * Verified shops and offers (FR-10). Live data when the shops.offers flag
 * is on; samples until then. Commerce stays off (D-30).
 */
export default async function ShopsPage() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.shopsPage.title}</h1>
        <p className="mt-1 text-muted">{t.shopsPage.intro}</p>
      </header>
      <Suspense fallback={<Samples locale={locale} t={t} />}>
        <Live locale={locale} t={t} />
      </Suspense>
    </div>
  );
}

async function Live({ locale, t }: { locale: Locale; t: Messages }) {
  if (!(await shopsLive())) return <Samples locale={locale} t={t} />;
  const { shops, offers } = await loadDirectory(locale);
  return <LiveDirectory locale={locale} t={t} shops={shops} offers={offers} />;
}

function Samples({ locale, t }: { locale: Locale; t: Messages }) {
  return (
    <>
      <PrototypeNotice t={t} />
      <SectionTitle>{t.shopsPage.offers}</SectionTitle>
      <ul className="grid gap-3 sm:grid-cols-2">
        {offers.map((o) => (
          <li key={o.id}>
            <Card>
              <p className="flex flex-wrap gap-2">
                {o.sponsored && (
                  <span className="rounded-full border border-secondary px-2 text-xs text-secondary">
                    {t.shopsPage.sponsored}
                  </span>
                )}
                <SampleBadge t={t} />
              </p>
              <div className="mt-2 text-lg font-semibold">
                {tx(locale, o.title)}
              </div>
              <div>{tx(locale, shopById(o.shopId)!.name)}</div>
              <p className="mt-1 text-sm">{tx(locale, o.terms)}</p>
              <div className="mt-1 text-xs text-muted">
                {fill(t.shopsPage.validUntil, {
                  date: fmtDate(locale, o.validUntil),
                })}
              </div>
            </Card>
          </li>
        ))}
      </ul>
      <SectionTitle>{t.shopsPage.shopsList}</SectionTitle>
      <ul className="grid gap-3 sm:grid-cols-3">
        {shops.map((s) => (
          <li key={s.id}>
            <Card>
              <div className="font-semibold">{tx(locale, s.name)}</div>
              <div className="text-sm text-muted">{tx(locale, s.district)}</div>
              <div className="text-sm">
                {fill(t.shopsPage.hours, { hours: s.hours })}
              </div>
              <div
                className={`mt-1 text-sm ${s.verified ? "text-success" : "text-muted"}`}
              >
                {s.verified ? `✓ ${t.shopsPage.verified}` : `⏳ ${t.shopsPage.pending}`}
              </div>
            </Card>
          </li>
        ))}
      </ul>
    </>
  );
}
