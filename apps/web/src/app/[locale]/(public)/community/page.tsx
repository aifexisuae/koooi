import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import {
  Card,
  PrototypeNotice,
  SampleBadge,
  SectionTitle,
  SpeciesNames,
  SpeciesTile,
} from "@/components/ui";
import type { Locale } from "@/i18n/config";
import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { clubsLive, loadEvents } from "@/lib/clubs";
import { cleanFilters, loadFeed } from "@/lib/community";
import { createPublicClient } from "@/lib/supabase/public";

import { PostCard } from "./post-card";
import { events, posts, speciesById, tx } from "@/prototype/data";
import { fill, fmtDate, fmtDateLong, fmtTime } from "@/prototype/format";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.communityPage.title, description: t.communityPage.intro };
}

/**
 * Public community feed (FR-08) and club events (FR-09), read-only. Real
 * posts show when the community.posts flag is on; until then, samples.
 */
export default async function CommunityPage({
  searchParams,
}: PageProps<"/[locale]/community">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.communityPage.title}</h1>
        <p className="mt-1 text-muted">{t.communityPage.intro}</p>
      </header>
      <div className="grid gap-6 md:grid-cols-[2fr_1fr]">
        <Suspense fallback={<SampleFeed locale={locale} t={t} />}>
          <Feed locale={locale} t={t} searchParams={searchParams} />
        </Suspense>
        <Suspense fallback={<Events locale={locale} t={t} />}>
          <LiveEvents locale={locale} t={t} />
        </Suspense>
      </div>
    </div>
  );
}

async function Feed({
  locale,
  t,
  searchParams,
}: {
  locale: Locale;
  t: Messages;
  searchParams: PageProps<"/[locale]/community">["searchParams"];
}) {
  const filters = cleanFilters(await searchParams);
  const feed = await loadFeed(locale, filters);
  if (!feed.on) return <SampleFeed locale={locale} t={t} />;
  const { data: regions } = await createPublicClient().rpc("list_regions", {
    p_locale: locale,
  });
  const districts = (regions ?? []).filter((r) => r.level === "district");
  const c = t.communityPage;
  return (
    <section aria-label={c.title} className="flex flex-col gap-3">
      <form className="flex flex-wrap items-end gap-2" role="search">
        <label className="flex flex-col gap-1 text-sm">
          <span className="font-medium">{c.filterDistrict}</span>
          <select
            name="district"
            defaultValue={filters.district ?? ""}
            className="min-h-11 rounded-control border border-neutral-200 bg-surface px-2"
          >
            <option value="">{c.allDistricts}</option>
            {districts.map((d) => (
              <option key={d.code} value={d.code}>
                {d.name}
              </option>
            ))}
          </select>
        </label>
        <label className="flex flex-col gap-1 text-sm">
          <span className="font-medium">{c.filterWater}</span>
          <select
            name="water"
            defaultValue={filters.water ?? ""}
            className="min-h-11 rounded-control border border-neutral-200 bg-surface px-2"
          >
            <option value="">{c.allWaters}</option>
            {(["backwater", "river", "sea", "reservoir", "pond"] as const).map(
              (w) => (
                <option key={w} value={w}>
                  {t.water[w]}
                </option>
              ),
            )}
          </select>
        </label>
        <label className="flex min-h-11 items-center gap-2 text-sm">
          <input
            type="checkbox"
            name="following"
            value="1"
            defaultChecked={filters.following}
          />
          {c.followingOnly}
        </label>
        {filters.species && (
          <input type="hidden" name="species" value={filters.species} />
        )}
        <button
          type="submit"
          className="min-h-11 rounded-control bg-primary px-4 font-semibold text-on-primary"
        >
          {c.filter}
        </button>
      </form>
      {feed.posts.length === 0 && <p>{c.empty}</p>}
      <ul className="flex flex-col gap-3">
        {feed.posts.map((p) => (
          <li key={p.id}>
            <PostCard post={p} locale={locale} t={t} link />
          </li>
        ))}
      </ul>
    </section>
  );
}

function SampleFeed({ locale, t }: { locale: Locale; t: Messages }) {
  return (
    <div className="flex flex-col gap-3">
      <PrototypeNotice t={t} />
      <ul className="flex flex-col gap-3">
        {posts.map((p) => {
          const sp = p.speciesId ? speciesById(p.speciesId) : undefined;
          return (
            <li key={p.id}>
              <Card>
                <div className="flex items-center gap-3">
                  <span
                    aria-hidden="true"
                    className="flex h-10 w-10 items-center justify-center rounded-full bg-aqua-100 font-bold"
                  >
                    {p.author[0]}
                  </span>
                  <div>
                    <div className="font-semibold">{p.author}</div>
                    <div className="text-sm text-muted">
                      {tx(locale, p.district)} · {fmtDate(locale, p.postedAt)},{" "}
                      {fmtTime(locale, p.postedAt)}
                    </div>
                  </div>
                </div>
                {sp && (
                  <div className="mt-3 flex items-center gap-3">
                    <SpeciesTile species={sp} />
                    <SpeciesNames species={sp} locale={locale} />
                  </div>
                )}
                <p className="mt-3">{tx(locale, p.body)}</p>
                <p className="mt-3 flex flex-wrap items-center gap-3 text-sm text-muted">
                  <span>
                    ♡ {fill(t.communityPage.reactions, { count: p.reactions })}
                  </span>
                  <span>
                    💬 {fill(t.communityPage.comments, { count: p.comments })}
                  </span>
                  <SampleBadge t={t} />
                </p>
              </Card>
            </li>
          );
        })}
      </ul>
    </div>
  );
}

/** Real club events once the clubs.events flag is on; samples until then. */
async function LiveEvents({ locale, t }: { locale: Locale; t: Messages }) {
  if (!(await clubsLive())) return <Events locale={locale} t={t} />;
  const events = await loadEvents(locale);
  const e = t.eventsPage;
  const states = e.states as Record<string, string>;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Kolkata" });
  return (
    <section aria-labelledby="events-title">
      <SectionTitle>
        <span id="events-title">{e.title}</span>
      </SectionTitle>
      <p className="mb-2 text-sm">
        <Link className="underline" href={`/${locale}/clubs`}>
          {t.clubsPage.link}
        </Link>
      </p>
      {events.length === 0 ? (
        <p className="text-muted">{e.none}</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {events.map((ev) => (
            <li key={ev.id}>
              <Card>
                <Link href={`/${locale}/events/${ev.id}`} className="font-semibold text-primary underline">
                  {ev.title}
                </Link>
                <div className="text-sm">{ev.club_name}</div>
                <div className="text-sm text-muted">
                  {when.format(new Date(ev.starts_at))} · {ev.district_name}
                </div>
                <div className="text-sm text-muted">
                  {states[ev.state] ?? ev.state} · {fill(e.registeredCount, { count: ev.registrations })}
                </div>
                {ev.sponsor_name && (
                  <span className="mt-1 inline-block rounded-full border border-secondary px-2 text-xs text-secondary">
                    {fill(e.sponsored, { name: ev.sponsor_name })}
                  </span>
                )}
              </Card>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function Events({ locale, t }: { locale: Locale; t: Messages }) {
  return (
    <section aria-labelledby="events-title">
      <SectionTitle>
        <span id="events-title">{t.communityPage.events}</span>
      </SectionTitle>
      <ul className="flex flex-col gap-3">
        {events.map((e) => (
          <li key={e.id}>
            <Card>
              <div className="font-semibold">{tx(locale, e.title)}</div>
              <div className="text-sm">{tx(locale, e.club)}</div>
              <div className="text-sm text-muted">
                {fmtDateLong(locale, e.startsAt)} · {tx(locale, e.district)}
              </div>
              <div className="text-sm text-muted">
                {fill(t.communityPage.entries, { count: e.entries })}
              </div>
            </Card>
          </li>
        ))}
      </ul>
    </section>
  );
}
