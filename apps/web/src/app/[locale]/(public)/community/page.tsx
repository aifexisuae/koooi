import type { Metadata } from "next";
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
import { cleanFilters, loadFeed, type FeedPost } from "@/lib/community";
import { createPublicClient } from "@/lib/supabase/public";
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
        <Events locale={locale} t={t} />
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
            <RealPost post={p} locale={locale} t={t} />
          </li>
        ))}
      </ul>
    </section>
  );
}

function RealPost({
  post: p,
  locale,
  t,
}: {
  post: FeedPost;
  locale: Locale;
  t: Messages;
}) {
  const c = t.communityPage;
  const num = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 2,
    numberingSystem: "latn",
  });
  const author = p.author_name ?? c.anonymous;
  const facts = [
    p.weight_g ? `${num.format(p.weight_g / 1000)} kg` : null,
    p.length_mm ? `${num.format(p.length_mm / 10)} cm` : null,
    p.released ? c.released : null,
  ].filter(Boolean);
  return (
    <Card>
      <div className="flex items-center gap-3">
        <span
          aria-hidden="true"
          className="flex h-10 w-10 items-center justify-center rounded-full bg-aqua-100 font-bold"
        >
          {author[0]}
        </span>
        <div>
          <div className="font-semibold">{author}</div>
          <div className="text-sm text-muted">
            {p.district_name}
            {p.water_type && (
              <>
                {" "}
                ·{" "}
                {(t.water as Record<string, string>)[p.water_type] ??
                  p.water_type}
              </>
            )}{" "}
            · {fmtDate(locale, p.created_at)}
          </div>
        </div>
      </div>
      {p.species_name && (
        <p className="mt-3 font-semibold">
          {p.species_slug ? (
            <a
              href={`/${locale}/species/${p.species_slug}`}
              className="underline"
            >
              {p.species_name}
            </a>
          ) : (
            p.species_name
          )}
          {facts.length > 0 && (
            <span className="font-normal text-muted">
              {" "}
              · {facts.join(" · ")}
            </span>
          )}
        </p>
      )}
      {p.photoUrls.length > 0 && (
        <div className="mt-3 grid grid-cols-2 gap-2">
          {p.photoUrls.map((u) => (
            // Signed, short-lived links to re-encoded copies; next/image would cache them.
            // eslint-disable-next-line @next/next/no-img-element
            <img
              key={u}
              src={u}
              alt={p.species_name ?? c.photoAlt}
              className="w-full rounded-card object-cover"
              loading="lazy"
            />
          ))}
        </div>
      )}
      {p.body && <p className="mt-3 whitespace-pre-line">{p.body}</p>}
    </Card>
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
