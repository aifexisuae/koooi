import type { Metadata } from "next";
import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { MerchantFrame } from "../frame";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.merchantPortal.redeem };
}

/**
 * Target of the angler's QR code. Staff land on their shop's redeem form
 * with the code filled in; nothing is redeemed until they confirm.
 */
export default async function RedeemLanding({ searchParams }: PageProps<"/[locale]/merchant/redeem">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.merchantPortal.redeem}</h1>}>
        <Pick searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Pick({ searchParams }: { searchParams: PageProps<"/[locale]/merchant/redeem">["searchParams"] }) {
  const locale = await getLocale();
  const t = await getMessages();
  await requireUser(locale);
  const { code: raw } = await searchParams;
  const code = (typeof raw === "string" ? raw : "").toUpperCase().replace(/[^A-Z0-9]/g, "").slice(0, 12);
  const { data } = await (await createClient()).rpc("my_shops");
  const shops = (data ?? []).filter((s) => s.state === "verified");
  if (shops.length === 1) redirect(`/${locale}/merchant/${shops[0].id}?code=${code}#redeem`);
  return (
    <div className="flex flex-col gap-4">
      <h1 className="text-3xl font-extrabold">{t.merchantPortal.redeem}</h1>
      {shops.length === 0 ? (
        <p className="text-muted">{t.merchantPortal.noShops}</p>
      ) : (
        <>
          <p>{t.merchantPortal.pickShop}</p>
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {shops.map((s) => (
              <li key={s.id} className="border-t border-neutral-100 first:border-t-0">
                <Link href={`/${locale}/merchant/${s.id}?code=${code}#redeem`} className="block px-4 py-3 font-semibold hover:bg-neutral-50">
                  {s.name}
                </Link>
              </li>
            ))}
          </ul>
        </>
      )}
    </div>
  );
}
