import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { saveOffer } from "../../../actions";
import { Check, Field, MerchantFrame, card, field, plainButton, primaryButton } from "../../../frame";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantPortal.editOffer };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const LANGS = ["ml", "en", "hi", "ar"] as const;

type Texts = Partial<Record<(typeof LANGS)[number], { title?: string; details?: string | null; terms?: string | null }>>;

/** Create or edit an offer in all four languages (ml + en to publish). */
export default async function OfferPage({ params, searchParams }: PageProps<"/[locale]/merchant/[shop]/offers/[offer]">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantPortal.newOffer}</h1>}>
        <Editor params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

/** datetime-local value in India time (the pilot region's zone). */
function local(iso: string | null | undefined, fallbackDays: number) {
  const d = iso ? new Date(iso) : new Date(Date.now() + fallbackDays * 86400000);
  const ist = new Date(d.getTime() + 330 * 60000);
  return ist.toISOString().slice(0, 16);
}

async function Editor({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/merchant/[shop]/offers/[offer]">["params"];
  searchParams: PageProps<"/[locale]/merchant/[shop]/offers/[offer]">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.merchantPortal;
  await requireUser(locale);
  const { shop: shopId, offer: offerId } = await params;
  if (!UUID.test(shopId) || (offerId !== "new" && !UUID.test(offerId))) notFound();
  const supabase = await createClient();
  const [{ data: details }, { data: offers }] = await Promise.all([
    supabase.rpc("shop_details", { p_shop: shopId }),
    supabase.rpc("shop_offers", { p_shop: shopId }),
  ]);
  const shop = details?.[0];
  if (!shop || (shop.role !== "owner" && shop.role !== "manager")) notFound();
  const offer = offerId === "new" ? null : (offers ?? []).find((o) => o.id === offerId);
  if (offerId !== "new" && !offer) notFound();
  const texts = (offer?.texts ?? {}) as Texts;
  const { error } = await searchParams;
  const stock = m.stockStates as Record<string, string>;
  const ful = m.fulfilments as Record<string, string>;
  // Datetimes are entered in India time; the browser sends no zone, so add it.
  const withZone = "+05:30";

  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/merchant/${shop.id}#offers`} className="text-sm font-semibold text-primary underline">
          {shop.name}
        </Link>
        <h1 className="text-3xl font-extrabold">{offer ? m.editOffer : m.newOffer}</h1>
        <p className="text-sm text-muted">{m.publishNeeds}</p>
        {error && (
          <p role="alert" className="font-semibold text-danger">
            {error === "publish" ? m.publishError : m.formError}
          </p>
        )}
      </header>
      <form action={saveOffer} className="flex flex-col gap-6">
        <input type="hidden" name="locale" value={locale} />
        <input type="hidden" name="shop" value={shop.id} />
        {offer && <input type="hidden" name="offer" value={offer.id} />}
        <input type="hidden" name="tz" value={withZone} />
        <div className="grid gap-4 lg:grid-cols-2">
          {LANGS.map((l) => (
            <fieldset key={l} className={card} lang={l} dir={l === "ar" ? "rtl" : "ltr"}>
              <legend className="px-1 text-sm font-bold">{t.languages[l]}</legend>
              <Field label={fill(m.titleIn, { lang: t.languages[l] })}>
                <input
                  name={`title_${l}`}
                  minLength={3}
                  maxLength={100}
                  defaultValue={texts[l]?.title ?? ""}
                  className={field}
                />
              </Field>
              <Field label={fill(m.detailsIn, { lang: t.languages[l] })}>
                <textarea name={`details_${l}`} maxLength={1000} rows={2} defaultValue={texts[l]?.details ?? ""} className={field} />
              </Field>
              <Field label={fill(m.termsIn, { lang: t.languages[l] })}>
                <textarea name={`terms_${l}`} maxLength={1000} rows={2} defaultValue={texts[l]?.terms ?? ""} className={field} />
              </Field>
            </fieldset>
          ))}
        </div>
        <div className={`${card} grid gap-3 md:grid-cols-3`}>
          <Field label={m.price}>
            <input name="price" inputMode="decimal" defaultValue={offer?.price ?? ""} className={field} dir="ltr" />
          </Field>
          <Field label={m.originalPrice}>
            <input name="original_price" inputMode="decimal" defaultValue={offer?.original_price ?? ""} className={field} dir="ltr" />
          </Field>
          <Field label={m.stock}>
            <select name="stock" defaultValue={offer?.stock ?? "in_stock"} className={field}>
              {Object.entries(stock).map(([k, v]) => (
                <option key={k} value={k}>
                  {v}
                </option>
              ))}
            </select>
          </Field>
          <Field label={m.startsAt}>
            <input name="starts_at" type="datetime-local" defaultValue={local(offer?.starts_at, 0)} className={field} />
          </Field>
          <Field label={m.endsAt}>
            <input name="ends_at" type="datetime-local" required defaultValue={local(offer?.ends_at, 30)} className={field} />
          </Field>
          <Field label={m.fulfilment}>
            <select name="fulfilment" defaultValue={offer?.fulfilment ?? "pickup"} className={field}>
              {Object.entries(ful).map(([k, v]) => (
                <option key={k} value={k}>
                  {v}
                </option>
              ))}
            </select>
          </Field>
          <Field label={m.maxClaims}>
            <input name="max_claims" type="number" min={1} max={100000} defaultValue={offer?.max_claims ?? ""} className={field} />
          </Field>
          <Field label={m.claimDays}>
            <input name="claim_days" type="number" min={1} max={60} required defaultValue={offer?.claim_days ?? 7} className={field} />
          </Field>
          <Check name="sponsored" label={m.sponsored} defaultChecked={offer?.sponsored ?? false} />
        </div>
        <div className="flex flex-wrap gap-2">
          <button type="submit" className={plainButton}>
            {m.save}
          </button>
          {offer?.state !== "published" && (
            <button type="submit" name="publish" value="1" className={primaryButton}>
              {m.publish}
            </button>
          )}
        </div>
      </form>
    </div>
  );
}
