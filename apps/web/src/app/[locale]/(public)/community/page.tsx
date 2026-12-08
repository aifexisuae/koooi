import type { Metadata } from "next";

import {
  Card,
  PrototypeNotice,
  SampleBadge,
  SectionTitle,
  SpeciesNames,
  SpeciesTile,
} from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { events, posts, speciesById, tx } from "@/prototype/data";
import { fill, fmtDate, fmtDateLong, fmtTime } from "@/prototype/format";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.communityPage.title, description: t.communityPage.intro };
}

/** Public community feed and club events (FR-08, FR-09), read-only. */
export default async function CommunityPage() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.communityPage.title}</h1>
        <p className="mt-1 text-muted">{t.communityPage.intro}</p>
      </header>
      <PrototypeNotice t={t} />
      <div className="grid gap-6 md:grid-cols-[2fr_1fr]">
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
                        {tx(locale, p.district)} · {fmtDate(locale, p.postedAt)}
                        , {fmtTime(locale, p.postedAt)}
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
      </div>
    </div>
  );
}
