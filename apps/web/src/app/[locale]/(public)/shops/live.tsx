import Link from "next/link";

import { Card, SectionTitle } from "@/components/ui";
import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import type { PublicOffer } from "@/lib/shops";
import { fill } from "@/prototype/format";

import { claimOffer } from "./claim";
import { ClaimButton } from "./claim-button";

export function claimLabels(t: Messages) {
  const s = t.shopsPage;
  return {
    claim: s.claim,
    yourCode: s.yourCode,
    codeOnce: s.codeOnce,
    useBy: s.useBy,
    alreadyClaimed: s.alreadyClaimed,
    claimError: s.claimError,
    signInToClaim: s.signInToClaim,
  };
}

/** A live offer with its claim button (FR-10/11). Sponsored offers are labelled. */
export function LiveOfferCard({
  offer: o,
  locale,
  t,
  showShop = true,
}: {
  offer: PublicOffer;
  locale: Locale;
  t: Messages;
  showShop?: boolean;
}) {
  const s = t.shopsPage;
  const m = t.merchantPortal;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium" });
  const money = (v: number) => new Intl.NumberFormat(locale, { maximumFractionDigits: 2 }).format(v);
  const fallback = o.text_locale !== locale;
  return (
    <Card>
      <div className="flex flex-col gap-2">
        <p className="flex flex-wrap gap-2 text-xs">
          {o.sponsored && <span className="rounded-full border border-secondary px-2 text-secondary">{s.sponsored}</span>}
          {o.sold_out && <span className="rounded-full bg-neutral-100 px-2">{s.soldOut}</span>}
          {o.stock === "limited" && !o.sold_out && (
            <span className="rounded-full bg-neutral-100 px-2">{(m.stockStates as Record<string, string>).limited}</span>
          )}
        </p>
        <div lang={o.text_locale} className="text-lg font-semibold">
          {o.title}
        </div>
        {showShop && (
          <Link href={`/${locale}/shops/${o.shop_slug}?o=${o.id}`} className="underline">
            {o.shop_name} · {o.district_name}
          </Link>
        )}
        {o.price != null && (
          <p>
            <span className="text-xl font-extrabold">{fill(s.price, { price: money(o.price) })}</span>
            {o.original_price != null && o.original_price > o.price && (
              <span className="ms-2 text-sm text-muted line-through">{fill(s.was, { price: money(o.original_price) })}</span>
            )}
          </p>
        )}
        {o.details && (
          <p lang={o.text_locale} className="text-sm">
            {o.details}
          </p>
        )}
        {o.terms && (
          <p lang={o.text_locale} className="text-sm text-muted">
            {o.terms}
          </p>
        )}
        <p className="text-xs text-muted">
          {(m.fulfilments as Record<string, string>)[o.fulfilment] ?? o.fulfilment} ·{" "}
          {fill(s.validUntil, { date: when.format(new Date(o.ends_at)) })}
        </p>
        {fallback && (
          <p className="text-xs text-muted">
            {fill(s.langNote, { lang: (t.languages as Record<string, string>)[o.text_locale] ?? o.text_locale })}
          </p>
        )}
        {!o.sold_out && (
          <ClaimButton
            action={claimOffer}
            hidden={{ offer: o.id }}
            labels={claimLabels(t)}
            locale={locale}
            signInHref={`/${locale}/sign-in`}
          />
        )}
      </div>
    </Card>
  );
}

export function LiveDirectory({
  locale,
  t,
  shops,
  offers,
}: {
  locale: Locale;
  t: Messages;
  shops: { slug: string; name: string; district_name: string; hours: string | null; live_offers: number }[];
  offers: PublicOffer[];
}) {
  const s = t.shopsPage;
  return (
    <>
      <SectionTitle>{s.offers}</SectionTitle>
      {offers.length === 0 ? (
        <p className="text-muted">{s.noOffers}</p>
      ) : (
        <ul className="grid gap-3 sm:grid-cols-2">
          {offers.map((o) => (
            <li key={o.id}>
              <LiveOfferCard offer={o} locale={locale} t={t} />
            </li>
          ))}
        </ul>
      )}
      <SectionTitle>{s.shopsList}</SectionTitle>
      {shops.length === 0 ? (
        <p className="text-muted">{s.noShops}</p>
      ) : (
        <ul className="grid gap-3 sm:grid-cols-3">
          {shops.map((sh) => (
            <li key={sh.slug}>
              <Card>
                <Link href={`/${locale}/shops/${sh.slug}`} className="font-semibold underline">
                  {sh.name}
                </Link>
                <div className="text-sm text-muted">{sh.district_name}</div>
                {sh.hours && <div className="text-sm">{fill(s.hours, { hours: sh.hours })}</div>}
                <div className="mt-1 text-sm text-success">✓ {s.verified}</div>
              </Card>
            </li>
          ))}
        </ul>
      )}
      <p>
        <Link href={`/${locale}/merchant`} className="font-semibold text-primary underline">
          {s.forMerchants}
        </Link>
      </p>
    </>
  );
}
