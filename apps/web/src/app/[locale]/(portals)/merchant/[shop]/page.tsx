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

import { createInvite, moveOffer, redeemCode, setStaff, updateShop } from "../actions";
import { Check, Field, MerchantFrame, card, field, plainButton, primaryButton } from "../frame";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantPortal.title };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** One shop: status, funnel, offers, counter redemption, staff, profile. */
export default async function ShopPage({ params, searchParams }: PageProps<"/[locale]/merchant/[shop]">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantPortal.title}</h1>}>
        <Shop params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

function iso(d: Date) {
  return d.toISOString().slice(0, 10);
}

async function Shop({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/merchant/[shop]">["params"];
  searchParams: PageProps<"/[locale]/merchant/[shop]">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.merchantPortal;
  await requireUser(locale);
  const { shop: shopId } = await params;
  if (!UUID.test(shopId)) notFound();
  const supabase = await createClient();
  const { data: details } = await supabase.rpc("shop_details", { p_shop: shopId });
  const shop = details?.[0];
  if (!shop) notFound();
  const q = await searchParams;
  const one = (k: string) => (typeof q[k] === "string" ? (q[k] as string) : undefined);
  const canManage = shop.role === "owner" || shop.role === "manager";
  const isOwner = shop.role === "owner";
  const to = new Date();
  const from = new Date(to.getTime() - 29 * 86400000);
  const commerce = await commerceLive();
  const [offersRes, dashRes, staffRes, regionsRes] = await Promise.all([
    supabase.rpc("shop_offers", { p_shop: shopId }),
    canManage
      ? supabase.rpc("shop_dashboard", { p_shop: shopId, p_from: iso(from), p_to: iso(to) })
      : Promise.resolve({ data: null }),
    canManage ? supabase.rpc("shop_staff_list", { p_shop: shopId }) : Promise.resolve({ data: null }),
    canManage ? supabase.rpc("list_regions", { p_locale: locale }) : Promise.resolve({ data: null }),
  ]);
  const sh = t.merchantShop;
  const offers = offersRes.data ?? [];
  const dash = dashRes.data ?? [];
  const staff = staffRes.data ?? [];
  const districts = (regionsRes.data ?? []).filter((r) => r.level === "district");
  const states = m.states as Record<string, string>;
  const roles = m.roles as Record<string, string>;
  const offerStates = m.offerStates as Record<string, string>;
  const num = new Intl.NumberFormat(locale);
  const rupees = new Intl.NumberFormat(locale, { style: "currency", currency: "INR", maximumFractionDigits: 0 });
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium" });
  const sum = (k: "clicks" | "claims" | "redemptions" | "verified_purchases") =>
    dash.reduce((a, r) => a + (r[k] ?? 0), 0);
  const total = dash.reduce((a, r) => a + Number(r.purchase_total ?? 0), 0);
  const error = one("error");
  const redeem = one("redeem");

  return (
    <div className="flex flex-col gap-8">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/merchant`} className="text-sm font-semibold text-primary underline">
          {m.back}
        </Link>
        <h1 className="text-3xl font-extrabold">{shop.name}</h1>
        <p className="text-muted">
          {roles[shop.role] ?? shop.role} · {states[shop.state] ?? shop.state}
        </p>
        {shop.state_reason && shop.state !== "verified" && (
          <p className="text-sm">{fill(m.note, { reason: shop.state_reason })}</p>
        )}
        {shop.state !== "verified" && canManage && <p className="text-sm text-muted">{m.notVerifiedYet}</p>}
        {error === "publish" && (
          <p role="alert" className="font-semibold text-danger">
            {m.publishError}
          </p>
        )}
      </header>

      <section id="redeem" aria-labelledby="redeem-t" className="flex flex-col gap-3">
        <h2 id="redeem-t" className="text-xl font-extrabold">
          {m.redeem}
        </h2>
        <p className="text-sm text-muted">{m.redeemHelp}</p>
        {redeem === "ok" && (
          <p role="status" className="rounded-2xl border-s-4 border-success bg-white p-3 font-semibold">
            ✓ {fill(m.redeemed, { title: one("title") ?? "" })}
          </p>
        )}
        {(redeem === "failed" || redeem === "paused") && (
          <p role="alert" className="font-semibold text-danger">
            {redeem === "paused" ? m.redeemPaused : m.redeemFailed}
          </p>
        )}
        <form action={redeemCode} className={`${card} md:flex-row md:items-end`}>
          <input type="hidden" name="locale" value={locale} />
          <input type="hidden" name="shop" value={shop.id} />
          <Field label={m.code}>
            <input
              name="code"
              required
              minLength={6}
              maxLength={20}
              autoComplete="off"
              defaultValue={one("code") ?? ""}
              className={`${field} font-mono uppercase tracking-widest`}
              dir="ltr"
            />
          </Field>
          <Field label={m.amount}>
            <input name="amount" inputMode="decimal" maxLength={12} className={field} dir="ltr" />
          </Field>
          <button type="submit" className={primaryButton}>
            {m.confirm}
          </button>
        </form>
      </section>

      {canManage && (
        <section id="dashboard" aria-labelledby="dash-t" className="flex flex-col gap-3">
          <h2 id="dash-t" className="text-xl font-extrabold">
            {m.dashboard}
          </h2>
          <dl className="grid grid-cols-2 gap-3 sm:grid-cols-5">
            {[
              [m.clicks, num.format(sum("clicks"))],
              [m.claims, num.format(sum("claims"))],
              [m.redemptions, num.format(sum("redemptions"))],
              [m.purchases, num.format(sum("verified_purchases"))],
              [m.purchaseTotal, rupees.format(total)],
            ].map(([label, value]) => (
              <div key={label} className="rounded-card bg-white p-3 shadow-soft">
                <dt className="text-sm text-muted">{label}</dt>
                <dd className="text-2xl font-extrabold">{value}</dd>
              </div>
            ))}
          </dl>
          <p className="text-sm text-muted">{m.funnelNote}</p>
          <a
            href={`/api/merchant/${shop.id}/redemptions?from=${iso(from)}&to=${iso(to)}&locale=${locale}`}
            className={`${plainButton} inline-flex items-center self-start`}
          >
            {m.exportCsv}
          </a>
        </section>
      )}

      {commerce && (
        <section id="commerce" aria-labelledby="commerce-t" className="flex flex-col gap-3">
          <h2 id="commerce-t" className="text-xl font-extrabold">
            {sh.section}
          </h2>
          <p className="text-sm text-muted">{sh.sectionIntro}</p>
          <div className="flex flex-wrap gap-2">
            <Link href={`/${locale}/merchant/${shop.id}/orders`} className={`${primaryButton} inline-flex items-center`}>
              {sh.orders}
            </Link>
            <Link href={`/${locale}/merchant/${shop.id}/products`} className={`${plainButton} inline-flex items-center`}>
              {sh.products}
            </Link>
          </div>
        </section>
      )}

      <section id="offers" aria-labelledby="offers-t" className="flex flex-col gap-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 id="offers-t" className="text-xl font-extrabold">
            {m.offers}
          </h2>
          {canManage && (
            <Link href={`/${locale}/merchant/${shop.id}/offers/new`} className={`${primaryButton} inline-flex items-center`}>
              {m.newOffer}
            </Link>
          )}
        </div>
        {offers.length === 0 ? (
          <p className="text-muted">{m.noOffers}</p>
        ) : (
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {offers.map((o) => (
              <li
                key={o.id}
                className="flex flex-wrap items-center justify-between gap-3 border-t border-neutral-100 px-4 py-3 first:border-t-0"
              >
                <div className="flex flex-col">
                  {canManage ? (
                    <Link href={`/${locale}/merchant/${shop.id}/offers/${o.id}`} className="font-semibold underline">
                      {o.title}
                    </Link>
                  ) : (
                    <span className="font-semibold">{o.title}</span>
                  )}
                  <span className="text-sm text-muted">
                    {offerStates[o.state] ?? o.state} · {when.format(new Date(o.ends_at))} ·{" "}
                    {fill(m.offerCounts, { claims: num.format(o.claims), redemptions: num.format(o.redemptions) })}
                  </span>
                </div>
                {canManage && o.state !== "archived" && (
                  <form action={moveOffer} className="flex gap-2">
                    <input type="hidden" name="locale" value={locale} />
                    <input type="hidden" name="shop" value={shop.id} />
                    <input type="hidden" name="offer" value={o.id} />
                    {o.state === "draft" && (
                      <button type="submit" name="state" value="published" className={plainButton}>
                        {m.publish}
                      </button>
                    )}
                    <button type="submit" name="state" value="archived" className={plainButton}>
                      {m.archive}
                    </button>
                  </form>
                )}
              </li>
            ))}
          </ul>
        )}
      </section>

      {canManage && (
        <section id="staff" aria-labelledby="staff-t" className="flex flex-col gap-3">
          <h2 id="staff-t" className="text-xl font-extrabold">
            {m.staff}
          </h2>
          {one("invite") && (
            <p role="status" className="rounded-2xl border-s-4 border-success bg-white p-3">
              {fill(m.inviteShown, { code: one("invite") ?? "" })}
            </p>
          )}
          {(error === "owner" || error === "limit") && (
            <p role="alert" className="font-semibold text-danger">
              {error === "owner" ? m.ownerNeeded : m.limit}
            </p>
          )}
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {staff.map((s) => (
              <li
                key={s.user_id}
                className="flex flex-wrap items-center justify-between gap-3 border-t border-neutral-100 px-4 py-3 first:border-t-0"
              >
                <span>
                  <span className="font-semibold">{s.display_name ?? "—"}</span> {s.is_me && m.you}
                  <span className="text-muted"> · {roles[s.role] ?? s.role}</span>
                </span>
                <div className="flex flex-wrap items-center gap-2">
                  {isOwner && (
                    <form action={setStaff} className="flex flex-wrap items-center gap-2">
                      <input type="hidden" name="locale" value={locale} />
                      <input type="hidden" name="shop" value={shop.id} />
                      <input type="hidden" name="user" value={s.user_id} />
                      <select
                        name="role"
                        defaultValue={s.role}
                        aria-label={m.setRole}
                        className="min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-3"
                      >
                        {Object.entries(roles).map(([k, v]) => (
                          <option key={k} value={k}>
                            {v}
                          </option>
                        ))}
                      </select>
                      <button type="submit" className={plainButton}>
                        {m.setRole}
                      </button>
                    </form>
                  )}
                  {(isOwner || s.is_me) && (
                    <form action={setStaff}>
                      <input type="hidden" name="locale" value={locale} />
                      <input type="hidden" name="shop" value={shop.id} />
                      <input type="hidden" name="user" value={s.user_id} />
                      <input type="hidden" name="role" value="" />
                      {s.is_me && <input type="hidden" name="leaving" value="1" />}
                      <button type="submit" className={plainButton}>
                        {s.is_me ? m.leave : m.remove}
                      </button>
                    </form>
                  )}
                </div>
              </li>
            ))}
          </ul>
          {isOwner && (
            <form action={createInvite} className={`${card} sm:flex-row sm:items-end`}>
              <input type="hidden" name="locale" value={locale} />
              <input type="hidden" name="shop" value={shop.id} />
              <Field label={m.inviteRole}>
                <select name="role" defaultValue="counter" className={field}>
                  <option value="counter">{roles.counter}</option>
                  <option value="manager">{roles.manager}</option>
                </select>
              </Field>
              <button type="submit" className={primaryButton}>
                {m.invite}
              </button>
            </form>
          )}
        </section>
      )}

      {canManage && (
        <section id="profile" aria-labelledby="profile-t" className="flex flex-col gap-3">
          <h2 id="profile-t" className="text-xl font-extrabold">
            {m.profile}
          </h2>
          <p className="text-sm text-muted">{m.renameNote}</p>
          {error === "form" && (
            <p role="alert" className="font-semibold text-danger">
              {m.formError}
            </p>
          )}
          <form action={updateShop} className={card}>
            <input type="hidden" name="locale" value={locale} />
            <input type="hidden" name="shop" value={shop.id} />
            <div className="grid gap-3 md:grid-cols-2">
              <Field label={m.name}>
                <input name="name" required minLength={2} maxLength={80} defaultValue={shop.name} className={field} />
              </Field>
              <Field label={m.district}>
                <select name="district" required defaultValue={shop.region_code} className={field}>
                  {districts.map((d) => (
                    <option key={d.code} value={d.code}>
                      {d.name}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={m.address}>
                <input name="address" required minLength={5} maxLength={300} defaultValue={shop.address} className={field} />
              </Field>
              <Field label={m.phone}>
                <input name="phone" type="tel" maxLength={20} defaultValue={shop.phone ?? ""} className={field} dir="ltr" />
              </Field>
              <Field label={m.hours}>
                <input name="hours" maxLength={200} defaultValue={shop.hours ?? ""} className={field} />
              </Field>
              <div className="flex flex-wrap gap-4">
                <Check name="pickup" label={m.pickup} defaultChecked={shop.pickup} />
                <Check name="delivery" label={m.delivery} defaultChecked={shop.delivery} />
              </div>
            </div>
            <Field label={m.about}>
              <textarea name="about" maxLength={1000} rows={3} defaultValue={shop.about ?? ""} className={field} />
            </Field>
            <button type="submit" className={primaryButton}>
              {m.save}
            </button>
          </form>
        </section>
      )}
    </div>
  );
}
