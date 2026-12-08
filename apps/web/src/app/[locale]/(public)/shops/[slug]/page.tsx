import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { loadShop, shopsLive } from "@/lib/shops";
import { fill } from "@/prototype/format";

import { countClick } from "../claim";
import { LiveOfferCard } from "../live";

export const instant = false;

const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export async function generateMetadata({ params }: PageProps<"/[locale]/shops/[slug]">): Promise<Metadata> {
  const t = await getMessages();
  const { slug } = await params;
  return { title: `${slug} · ${t.shopsPage.title}` };
}

/** A verified shop and its live offers. 404 while the flag is off. */
export default async function ShopPage({ params, searchParams }: PageProps<"/[locale]/shops/[slug]">) {
  const t = await getMessages();
  return (
    <Suspense fallback={<h1 className="text-3xl font-bold">{t.shopsPage.title}</h1>}>
      <Shop params={params} searchParams={searchParams} />
    </Suspense>
  );
}

async function Shop({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/shops/[slug]">["params"];
  searchParams: PageProps<"/[locale]/shops/[slug]">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const s = t.shopsPage;
  const { slug } = await params;
  if (!SLUG.test(slug) || !(await shopsLive())) notFound();
  const { shop, offers } = await loadShop(locale, slug);
  if (!shop) notFound();
  const { o } = await searchParams;
  if (typeof o === "string" && UUID.test(o)) await countClick(o);
  return (
    <div className="flex flex-col gap-4">
      <header className="flex flex-col gap-1">
        <h1 className="text-3xl font-bold">{shop.name}</h1>
        <p className="text-muted">
          {shop.district_name} · <span className="text-success">✓ {s.verified}</span>
        </p>
        {shop.about && <p>{shop.about}</p>}
        <p className="text-sm">{fill(s.address, { address: shop.address })}</p>
        {shop.hours && <p className="text-sm">{fill(s.hours, { hours: shop.hours })}</p>}
        {shop.phone && (
          <a href={`tel:${shop.phone.replace(/\s/g, "")}`} className="text-sm font-semibold text-primary underline" dir="ltr">
            {fill(s.call, { phone: shop.phone })}
          </a>
        )}
      </header>
      <h2 className="text-xl font-extrabold">{s.offers}</h2>
      {offers.length === 0 ? (
        <p className="text-muted">{s.noOffers}</p>
      ) : (
        <ul className="grid gap-3 sm:grid-cols-2">
          {offers.map((offer) => (
            <li key={offer.id}>
              <LiveOfferCard offer={offer} locale={locale} t={t} showShop={false} />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
