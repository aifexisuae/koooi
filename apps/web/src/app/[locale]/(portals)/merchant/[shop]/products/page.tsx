import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { commerceLive, formatMinor } from "@/lib/commerce";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { adjustStock, setProductState } from "../../commerce-actions";
import { MerchantFrame, field, plainButton, primaryButton } from "../../frame";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantShop.products };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

type Variant = {
  id: string;
  label: string;
  sku: string | null;
  price_minor: number;
  currency: string;
  active: boolean;
  on_hand: number;
  reserved: number;
};

/** A shop's products with stock per size/pack (reserve online, pay at the shop). */
export default async function ProductsPage({ params, searchParams }: PageProps<"/[locale]/merchant/[shop]/products">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantShop.products}</h1>}>
        <Products params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Products({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/merchant/[shop]/products">["params"];
  searchParams: PageProps<"/[locale]/merchant/[shop]/products">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const s = t.merchantShop;
  await requireUser(locale);
  const { shop: shopId } = await params;
  if (!UUID.test(shopId) || !(await commerceLive())) notFound();
  const supabase = await createClient();
  const [{ data: details }, { data: products }] = await Promise.all([
    supabase.rpc("shop_details", { p_shop: shopId }),
    supabase.rpc("shop_products", { p_shop: shopId }),
  ]);
  const shop = details?.[0];
  if (!shop) notFound();
  const canManage = shop.role === "owner" || shop.role === "manager";
  const { error } = await searchParams;
  const states = s.productStates as Record<string, string>;
  const num = new Intl.NumberFormat(locale);

  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/merchant/${shop.id}#commerce`} className="text-sm font-semibold text-primary underline">
          {shop.name}
        </Link>
        <h1 className="text-3xl font-extrabold">{s.products}</h1>
        {error === "stock" && (
          <p role="alert" className="font-semibold text-danger">
            {s.stockError}
          </p>
        )}
        {(error === "form" || error === "sell") && (
          <p role="alert" className="font-semibold text-danger">
            {error === "sell" ? s.sellError : s.formError}
          </p>
        )}
      </header>

      {canManage && (
        <Link
          href={`/${locale}/merchant/${shop.id}/products/new`}
          className={`${primaryButton} inline-flex items-center`}
        >
          {s.newProduct}
        </Link>
      )}

      {(products ?? []).length === 0 ? (
        <p className="text-muted">{s.noProducts}</p>
      ) : (
        <ul className="flex flex-col gap-4">
          {(products ?? []).map((p) => (
            <li key={p.id} className="flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="flex flex-col">
                  {canManage ? (
                    <Link href={`/${locale}/merchant/${shop.id}/products/${p.id}`} className="font-semibold underline">
                      {p.name}
                    </Link>
                  ) : (
                    <span className="font-semibold">{p.name}</span>
                  )}
                  <span className="text-sm text-muted">{states[p.state] ?? p.state}</span>
                </div>
                {canManage && p.state !== "archived" && (
                  <form action={setProductState}>
                    <input type="hidden" name="locale" value={locale} />
                    <input type="hidden" name="shop" value={shop.id} />
                    <input type="hidden" name="product" value={p.id} />
                    <button
                      type="submit"
                      name="state"
                      value={p.state === "draft" ? "active" : "archived"}
                      className={plainButton}
                    >
                      {p.state === "draft" ? s.sell : s.archive}
                    </button>
                  </form>
                )}
              </div>
              {((p.variants ?? []) as Variant[]).map((v) => (
                <div
                  key={v.id}
                  id={`v-${v.id}`}
                  className="flex flex-wrap items-end justify-between gap-3 border-t border-neutral-100 pt-3"
                >
                  <div className="flex flex-col">
                    <span className="font-semibold">
                      {v.label} · {formatMinor(locale, v.price_minor, v.currency)}
                    </span>
                    <span className="text-sm text-muted">
                      {s.stock}: {num.format(v.on_hand - v.reserved)} · {s.held}: {num.format(v.reserved)}
                    </span>
                  </div>
                  <form action={adjustStock} className="flex flex-wrap items-end gap-2">
                    <input type="hidden" name="locale" value={locale} />
                    <input type="hidden" name="shop" value={shop.id} />
                    <input type="hidden" name="variant" value={v.id} />
                    <label className="flex flex-col gap-1">
                      <span className="text-sm font-semibold text-muted">{s.stockChange}</span>
                      <input
                        name="delta"
                        inputMode="numeric"
                        pattern="[−-]?[0-9]{1,6}"
                        required
                        className={`${field} w-32`}
                        dir="ltr"
                      />
                    </label>
                    <label className="flex flex-col gap-1">
                      <span className="text-sm font-semibold text-muted">{s.stockNote}</span>
                      <input name="note" maxLength={200} className={`${field} w-48`} />
                    </label>
                    <button type="submit" className={plainButton}>
                      {s.updateStock}
                    </button>
                  </form>
                </div>
              ))}
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
