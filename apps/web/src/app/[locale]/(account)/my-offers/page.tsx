import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { newClaimCode } from "../../(public)/shops/claim";
import { ClaimButton } from "../../(public)/shops/claim-button";
import { claimLabels } from "../../(public)/shops/live";
import { cancelClaim } from "./actions";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.shopsPage.myClaims, robots: { index: false } };
}

/** Offers I claimed: status, a new code when needed, cancel. */
export default async function MyOffersPage() {
  const t = await getMessages();
  if (!authEnabled) {
    return (
      <>
        <h1 className="text-2xl font-bold">{t.auth.unavailableTitle}</h1>
        <p>{t.auth.unavailableBody}</p>
      </>
    );
  }
  return (
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.shopsPage.myClaims}</h1>}>
      <Claims />
    </Suspense>
  );
}

async function Claims() {
  const locale = await getLocale();
  const t = await getMessages();
  const s = t.shopsPage;
  await requireUser(locale);
  const { data } = await (await createClient()).rpc("my_claims", { p_locale: locale });
  const claims = data ?? [];
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium" });
  const states = s.claimStates as Record<string, string>;
  return (
    <div className="flex flex-col gap-4">
      <h1 className="text-3xl font-extrabold">{s.myClaims}</h1>
      {claims.length === 0 && (
        <p className="text-muted">
          <Link href={`/${locale}/shops`} className="underline">
            {s.noOffers}
          </Link>
        </p>
      )}
      <ul className="flex flex-col gap-3">
        {claims.map((c) => (
          <li key={c.id} className="flex flex-col gap-2 rounded-card bg-white p-4 shadow-soft">
            <span className="font-semibold">{c.title}</span>
            <span className="text-sm text-muted">
              <Link href={`/${locale}/shops/${c.shop_slug}`} className="underline">
                {c.shop_name}
              </Link>{" "}
              · {states[c.state] ?? c.state} · {fill(s.useBy, { date: when.format(new Date(c.expires_at)) })} · …
              <span dir="ltr">{c.code_hint}</span>
            </span>
            {c.state === "claimed" && (
              <div className="flex flex-wrap items-start gap-2">
                <ClaimButton
                  action={newClaimCode}
                  hidden={{ claim: c.id, expires: c.expires_at }}
                  labels={{ ...claimLabels(t), claim: s.newCode }}
                  locale={locale}
                  signInHref={`/${locale}/sign-in`}
                />
                <form action={cancelClaim}>
                  <input type="hidden" name="locale" value={locale} />
                  <input type="hidden" name="claim" value={c.id} />
                  <button type="submit" className="min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-4 font-semibold">
                    {s.cancelClaim}
                  </button>
                </form>
              </div>
            )}
          </li>
        ))}
      </ul>
    </div>
  );
}
