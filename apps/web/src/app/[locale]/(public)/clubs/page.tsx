import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { Card } from "@/components/ui";
import type { Locale } from "@/i18n/config";
import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { clubsLive } from "@/lib/clubs";
import { authEnabled } from "@/lib/supabase/config";
import { createPublicClient } from "@/lib/supabase/public";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { joinClubFromList } from "./actions";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.clubsPage.title, description: t.clubsPage.intro };
}

/** Public list of verified angling clubs (FR-09), shown while clubs.events is on. */
export default async function ClubsPage({ searchParams }: PageProps<"/[locale]/clubs">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex max-w-3xl flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.clubsPage.title}</h1>
        <p className="mt-1 text-muted">{t.clubsPage.intro}</p>
      </header>
      <Suspense fallback={<p className="text-muted">…</p>}>
        <ClubList locale={locale} t={t} searchParams={searchParams} />
      </Suspense>
      <p className="text-sm">
        <Link className="underline" href={`/${locale}/organiser`}>
          {t.clubsPage.startClub}
        </Link>
      </p>
    </div>
  );
}

async function ClubList({
  locale,
  t,
  searchParams,
}: {
  locale: Locale;
  t: Messages;
  searchParams: PageProps<"/[locale]/clubs">["searchParams"];
}) {
  const c = t.clubsPage;
  if (!(await clubsLive())) return <p className="text-muted">{c.notYet}</p>;
  const { joined, error } = await searchParams;
  // Signed-in readers see whether they are members; guests get the public list.
  const client = authEnabled ? await createClient() : createPublicClient();
  const { data } = await client.rpc("list_clubs", { p_locale: locale });
  const clubs = data ?? [];
  return (
    <>
      {error && (
        <p role="alert" className="font-semibold text-red-700">
          {c.joinFailed}
        </p>
      )}
      {clubs.length === 0 ? (
        <p className="text-muted">{c.none}</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {clubs.map((club) => (
            <li key={club.slug} id={`club-${club.slug}`}>
              <Card>
                <div className="flex flex-wrap items-baseline justify-between gap-2">
                  <h2 className="text-lg font-semibold">{club.name}</h2>
                  <span className="text-sm text-muted">
                    {club.district_name} · {fill(c.members, { count: club.members })}
                  </span>
                </div>
                {club.about && <p className="mt-1">{club.about}</p>}
                <div className="mt-2">
                  {club.is_member ? (
                    <p role={joined === club.slug ? "status" : undefined} className="text-sm font-semibold">
                      ✓ {c.member}
                    </p>
                  ) : (
                    authEnabled && (
                      <form action={joinClubFromList}>
                        <input type="hidden" name="locale" value={locale} />
                        <input type="hidden" name="club" value={club.slug} />
                        <button
                          type="submit"
                          className="min-h-11 rounded-2xl bg-primary px-4 font-bold text-on-primary hover:brightness-110"
                        >
                          {c.join}
                        </button>
                      </form>
                    )
                  )}
                </div>
              </Card>
            </li>
          ))}
        </ul>
      )}
    </>
  );
}
