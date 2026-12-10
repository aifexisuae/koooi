import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { commerceLive } from "@/lib/commerce";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { saveProduct, saveVariant } from "../../../commerce-actions";
import { Field, MerchantFrame, card, field, plainButton, primaryButton } from "../../../frame";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantShop.editProduct };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const LANGS = ["ml", "en", "hi", "ar"] as const;

type Texts = Partial<Record<(typeof LANGS)[number], { name?: string; description?: string | null }>>;
type Variant = { id: string; label: string; sku: string | null; price_minor: number; active: boolean };

/** Create or edit a product (names in four languages) and its sizes/prices. */
export default async function ProductPage({ params, searchParams }: PageProps<"/[locale]/merchant/[shop]/products/[product]">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantShop.newProduct}</h1>}>
        <Editor params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Editor({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/merchant/[shop]/products/[product]">["params"];
  searchParams: PageProps<"/[locale]/merchant/[shop]/products/[product]">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const s = t.merchantShop;
  await requireUser(locale);
  const { shop: shopId, product: productId } = await params;
  if (!UUID.test(shopId) || (productId !== "new" && !UUID.test(productId))) notFound();
  if (!(await commerceLive())) notFound();
  const supabase = await createClient();
  const [{ data: details }, { data: products }] = await Promise.all([
    supabase.rpc("shop_details", { p_shop: shopId }),
    supabase.rpc("shop_products", { p_shop: shopId }),
  ]);
  const shop = details?.[0];
  if (!shop || (shop.role !== "owner" && shop.role !== "manager")) notFound();
  const product = productId === "new" ? null : (products ?? []).find((p) => p.id === productId);
  if (productId !== "new" && !product) notFound();
  const texts = (product?.texts ?? {}) as Texts;
  const variants = (product?.variants ?? []) as Variant[];
  const { error } = await searchParams;
  const rupees = (minor: number) => (minor / 100).toFixed(2);

  const hidden = (
    <>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="shop" value={shop.id} />
      {product && <input type="hidden" name="product" value={product.id} />}
    </>
  );

  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/merchant/${shop.id}/products`} className="text-sm font-semibold text-primary underline">
          {s.products}
        </Link>
        <h1 className="text-3xl font-extrabold">{product ? s.editProduct : s.newProduct}</h1>
        <p className="text-sm text-muted">{s.publishNeeds}</p>
        <p className="text-sm text-muted">{s.pickupOnly}</p>
        {error && (
          <p role="alert" className="font-semibold text-danger">
            {error === "sell" ? s.sellError : s.formError}
          </p>
        )}
      </header>

      <form action={saveProduct} className="flex flex-col gap-6">
        {hidden}
        <div className="grid gap-4 lg:grid-cols-2">
          {LANGS.map((l) => (
            <fieldset key={l} className={card} lang={l} dir={l === "ar" ? "rtl" : "ltr"}>
              <legend className="px-1 text-sm font-bold">{t.languages[l]}</legend>
              <Field label={fill(s.nameIn, { lang: t.languages[l] })}>
                <input name={`name_${l}`} minLength={2} maxLength={120} defaultValue={texts[l]?.name ?? ""} className={field} />
              </Field>
              <Field label={fill(s.descriptionIn, { lang: t.languages[l] })}>
                <textarea
                  name={`description_${l}`}
                  maxLength={2000}
                  rows={2}
                  defaultValue={texts[l]?.description ?? ""}
                  className={field}
                />
              </Field>
            </fieldset>
          ))}
        </div>
        <div className="flex flex-wrap gap-2">
          <button type="submit" className={plainButton}>
            {s.save}
          </button>
          {product?.state === "draft" && (
            <button type="submit" name="sell" value="1" className={primaryButton}>
              {s.sell}
            </button>
          )}
        </div>
      </form>

      {product && (
        <section id="options" aria-labelledby="options-t" className="flex flex-col gap-3">
          <h2 id="options-t" className="text-xl font-extrabold">
            {s.options}
          </h2>
          {variants.length === 0 && <p className="text-muted">{s.noOptions}</p>}
          {[...variants, null].map((v) => (
            <form key={v?.id ?? "new"} action={saveVariant} className={`${card} grid items-end gap-3 md:grid-cols-5`}>
              {hidden}
              {v && <input type="hidden" name="variant" value={v.id} />}
              <Field label={s.optionLabel}>
                <input name="label" required maxLength={60} defaultValue={v?.label ?? ""} className={field} />
              </Field>
              <Field label={s.price}>
                <input
                  name="price"
                  required
                  inputMode="decimal"
                  pattern="[0-9]{1,7}([.][0-9]{1,2})?"
                  defaultValue={v ? rupees(v.price_minor) : ""}
                  className={field}
                  dir="ltr"
                />
              </Field>
              <Field label={s.sku}>
                <input name="sku" maxLength={40} defaultValue={v?.sku ?? ""} className={field} dir="ltr" />
              </Field>
              <Field label={s.active}>
                <select name="active" defaultValue={v && !v.active ? "off" : "on"} className={field}>
                  <option value="on">{s.productStates.active}</option>
                  <option value="off">{s.productStates.archived}</option>
                </select>
              </Field>
              <button type="submit" className={v ? plainButton : primaryButton}>
                {v ? s.saveOption : s.addOption}
              </button>
            </form>
          ))}
        </section>
      )}
    </div>
  );
}
