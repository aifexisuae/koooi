import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { commerceLive, formatMinor } from "@/lib/commerce";
import { authEnabled } from "@/lib/supabase/config";
import { fill } from "@/prototype/format";
import { createClient } from "@/lib/supabase/server";

import { setOrderState } from "../../commerce-actions";
import { MerchantFrame, field, plainButton, primaryButton } from "../../frame";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantShop.orders };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const FILTERS = ["all", "placed", "accepted", "ready", "collected", "closed"] as const;
const CLOSED = ["declined", "cancelled", "expired"];
const NEXT: Record<string, "accepted" | "ready" | "collected"> = { placed: "accepted", accepted: "ready", ready: "collected" };

type Item = { id: string; product_name: string; variant_label: string; qty: number; line_minor: number };
type Detail = { items: Item[] };

/** A shop's orders: accept, ready, collected (paid at the shop) or decline. */
export default async function OrdersPage({ params, searchParams }: PageProps<"/[locale]/merchant/[shop]/orders">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantShop.orders}</h1>}>
        <Orders params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Orders({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/merchant/[shop]/orders">["params"];
  searchParams: PageProps<"/[locale]/merchant/[shop]/orders">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const s = t.merchantShop;
  await requireUser(locale);
  const { shop: shopId } = await params;
  if (!UUID.test(shopId) || !(await commerceLive())) notFound();
  const q = await searchParams;
  const one = (k: string) => (typeof q[k] === "string" ? (q[k] as string) : undefined);
  const filter = FILTERS.find((f) => f === one("state")) ?? "all";
  const supabase = await createClient();
  const [{ data: details }, { data: orders }] = await Promise.all([
    supabase.rpc("shop_details", { p_shop: shopId }),
    supabase.rpc("shop_orders", { p_shop: shopId }),
  ]);
  const shown = (orders ?? []).filter((o) =>
    filter === "all" ? true : filter === "closed" ? CLOSED.includes(o.state) : o.state === filter,
  );
  const shop = details?.[0];
  if (!shop) notFound();
  const orderStates = s.orderStates as Record<string, string>;
  const filters = s.filters as Record<string, string>;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short" });
  const day = new Intl.DateTimeFormat(locale, { dateStyle: "medium" });
  const marks = { accepted: s.accept, ready: s.markReady, collected: s.markCollected };

  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/merchant/${shop.id}#commerce`} className="text-sm font-semibold text-primary underline">
          {shop.name}
        </Link>
        <h1 className="text-3xl font-extrabold">{s.orders}</h1>
        <p className="text-sm text-muted">{s.payNote}</p>
        {(one("error") === "state" || one("error") === "decline") && (
          <p role="alert" className="font-semibold text-danger">
            {one("error") === "decline" ? s.declineError : s.stateError}
          </p>
        )}
      </header>

      <nav aria-label={s.orders} className="flex flex-wrap gap-2">
        {FILTERS.map((f) => (
          <Link
            key={f}
            href={`/${locale}/merchant/${shop.id}/orders${f === "all" ? "" : `?state=${f}`}`}
            aria-current={f === filter ? "page" : undefined}
            className={`${plainButton} inline-flex items-center ${f === filter ? "border-primary text-primary" : ""}`}
          >
            {filters[f]}
          </Link>
        ))}
      </nav>

      {shown.length === 0 ? (
        <p className="text-muted">{s.noOrders}</p>
      ) : (
        <ul className="flex flex-col gap-4">
          {shown.map((o) => {
            const items = ((o.detail as Detail | null)?.items ?? []) as Item[];
            const next = NEXT[o.state];
            const open = o.state === "placed" || o.state === "accepted" || o.state === "ready";
            return (
              <li key={o.id} id={`o-${o.id}`} className="flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex flex-col">
                    <span className="font-bold" dir="ltr">
                      {o.ref}
                    </span>
                    <span className="text-sm text-muted">
                      {orderStates[o.state] ?? o.state} · {when.format(new Date(o.created_at))}
                    </span>
                    {open && (
                      <span className="text-sm">{fill(s.collectBy, { date: day.format(new Date(o.expires_at)) })}</span>
                    )}
                    <span className="text-sm">
                      {s.buyer}: {o.buyer_name ?? "—"}
                    </span>
                  </div>
                  {next && (
                    <form action={setOrderState}>
                      <input type="hidden" name="locale" value={locale} />
                      <input type="hidden" name="shop" value={shop.id} />
                      <input type="hidden" name="order" value={o.id} />
                      <button type="submit" name="state" value={next} className={primaryButton}>
                        {marks[next]}
                      </button>
                    </form>
                  )}
                </div>
                <ul className="flex flex-col gap-1 text-sm">
                  {items.map((i) => (
                    <li key={i.id} className="flex justify-between gap-2">
                      <span>
                        {i.qty} × {i.product_name} ({i.variant_label})
                      </span>
                      <span>{formatMinor(locale, i.line_minor, o.currency)}</span>
                    </li>
                  ))}
                  <li className="flex justify-between gap-2 border-t border-neutral-100 pt-1 font-bold">
                    <span>{s.total}</span>
                    <span>{formatMinor(locale, o.total_minor, o.currency)}</span>
                  </li>
                </ul>
                {open && (
                  <details>
                    <summary className="cursor-pointer font-semibold text-danger">{s.decline}</summary>
                    <form action={setOrderState} className="mt-3 flex flex-col gap-3">
                      <input type="hidden" name="locale" value={locale} />
                      <input type="hidden" name="shop" value={shop.id} />
                      <input type="hidden" name="order" value={o.id} />
                      <input type="hidden" name="state" value="declined" />
                      <label className="flex flex-col gap-1">
                        <span className="text-sm font-semibold text-muted">{s.declineReason}</span>
                        <input name="reason" required minLength={3} maxLength={300} className={field} />
                      </label>
                      <button type="submit" className={plainButton}>
                        {s.declineSend}
                      </button>
                    </form>
                  </details>
                )}
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}
