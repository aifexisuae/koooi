import type { Metadata } from "next";

import { Card, PrototypeNotice, SampleBadge, SectionTitle } from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { offers, shopById, shops, tx } from "@/prototype/data";
import { fill, fmtDate } from "@/prototype/format";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.shopsPage.title, description: t.shopsPage.intro };
}

/** Verified shops and offers (FR-10). Commerce stays off (D-30). */
export default async function ShopsPage() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.shopsPage.title}</h1>
        <p className="mt-1 text-muted">{t.shopsPage.intro}</p>
      </header>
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
    </div>
  );
}
