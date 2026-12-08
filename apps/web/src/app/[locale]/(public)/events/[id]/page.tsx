import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { Card, SectionTitle } from "@/components/ui";
import type { Locale } from "@/i18n/config";
import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { getCurrentUser } from "@/lib/auth";
import { clubsLive } from "@/lib/clubs";
import { createPublicClient } from "@/lib/supabase/public";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { joinEventClub, registerForEvent, submitEventEntry, withdrawEventEntry } from "../actions";

export const instant = false;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const button = "min-h-12 self-start rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110";
const plain = "min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-4 font-semibold hover:bg-neutral-50";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.eventsPage.title };
}

/**
 * One club event (FR-09): details, register, enter a diary catch, my
 * entries and published results. Only shows while clubs.events is on.
 */
export default async function EventPage({ params, searchParams }: PageProps<"/[locale]/events/[id]">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <div className="flex flex-col gap-6">
      <Link href={`/${locale}/community`} className="text-sm font-semibold text-primary underline">
        {t.eventsPage.back}
      </Link>
      <Suspense fallback={<h1 className="text-3xl font-bold">{t.eventsPage.title}</h1>}>
        <EventDetails locale={locale} t={t} params={params} searchParams={searchParams} />
      </Suspense>
    </div>
  );
}

/** Request time (this page is rendered per request). */
function currentTime() {
  return Date.now();
}

async function EventDetails({
  locale,
  t,
  params,
  searchParams,
}: {
  locale: Locale;
  t: Messages;
  params: PageProps<"/[locale]/events/[id]">["params"];
  searchParams: PageProps<"/[locale]/events/[id]">["searchParams"];
}) {
  const { id } = await params;
  if (!UUID.test(id) || !(await clubsLive())) notFound();
  const user = await getCurrentUser();
  const supabase = user ? await createClient() : createPublicClient();
  const { data } = await supabase.rpc("list_events", { p_locale: locale, p_event_id: id });
  const ev = data?.[0];
  if (!ev) notFound();
  const e = t.eventsPage;
  const q = await searchParams;
  const error = typeof q.error === "string" ? q.error : undefined;
  const now = currentTime();
  const started = new Date(ev.starts_at).getTime() <= now;
  const open = ev.state === "published" && now <= new Date(ev.submit_until).getTime();
  const [resultsRes, entriesRes, catchesRes, clubsRes] = await Promise.all([
    ev.state === "results" ? supabase.rpc("event_results", { p_event: id }) : Promise.resolve({ data: [] }),
    user && ev.registered ? supabase.rpc("my_entries", { p_event: id, p_locale: locale }) : Promise.resolve({ data: [] }),
    user && ev.registered && open && started
      ? supabase.rpc("list_my_catches", { p_locale: locale })
      : Promise.resolve({ data: [] }),
    user && ev.members_only ? supabase.rpc("my_clubs") : Promise.resolve({ data: [] }),
  ]);
  const results = resultsRes.data ?? [];
  const entries = entriesRes.data ?? [];
  const entered = new Set(entries.filter((x) => x.review_state !== "withdrawn").map((x) => x.catch_id));
  const from = new Date(ev.starts_at).getTime() - 86400000;
  const to = new Date(ev.ends_at).getTime();
  const catches = (catchesRes.data ?? []).filter((c) => {
    const at = new Date(c.caught_at).getTime();
    return !c.deleted && !entered.has(c.id) && at >= from && at <= to;
  });
  const isMember = (clubsRes.data ?? []).some((c) => c.slug === ev.club_slug);
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Kolkata" });
  const waterTypes = t.organiserPortal.waterTypes as Record<string, string>;
  const scorings = t.organiserPortal.scorings as Record<string, string>;
  const errors = e.errors as Record<string, string>;
  const reviewStates = e.reviewStates as Record<string, string>;
  const score = (v: number) =>
    ev.scoring === "heaviest"
      ? fill(t.organiserPortal.grams, { value: v })
      : ev.scoring === "longest"
        ? fill(t.organiserPortal.mm, { value: v })
        : String(v);
  const hidden = (
    <>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="event" value={ev.id} />
    </>
  );

  return (
    <>
      <header className="flex flex-col gap-1">
        <h1 className="text-3xl font-bold" lang={ev.text_locale}>
          {ev.title}
        </h1>
        <p>
          {ev.club_name} · {ev.district_name}
        </p>
        <p className="text-muted">
          {fill(e.dates, { start: when.format(new Date(ev.starts_at)), end: when.format(new Date(ev.ends_at)) })}
        </p>
        {ev.sponsor_name && (
          <span className="inline-block self-start rounded-full border border-secondary px-2 text-xs text-secondary">
            {fill(e.sponsored, { name: ev.sponsor_name })}
          </span>
        )}
      </header>

      <Card>
        <dl className="grid gap-2 sm:grid-cols-2">
          <div>
            <dt className="text-sm text-muted">{e.scoring}</dt>
            <dd className="font-semibold">{scorings[ev.scoring] ?? ev.scoring}</dd>
          </div>
          <div>
            <dt className="text-sm text-muted">{e.species}</dt>
            <dd>{ev.species_names.length ? ev.species_names.join(", ") : e.anySpecies}</dd>
          </div>
          <div>
            <dt className="text-sm text-muted">{e.waters}</dt>
            <dd>{ev.water_types.length ? ev.water_types.map((w) => waterTypes[w] ?? w).join(", ") : e.anyWater}</dd>
          </div>
          <div>
            <dt className="text-sm text-muted">{fill(e.submitUntil, { time: when.format(new Date(ev.submit_until)) })}</dt>
            <dd>
              {fill(e.maxEntries, { count: ev.max_entries })} · {fill(e.registeredCount, { count: ev.registrations })}
            </dd>
          </div>
        </dl>
        {ev.members_only && <p className="mt-2 text-sm font-semibold">{e.membersOnly}</p>}
        {ev.rules && (
          <>
            <h2 className="mt-3 font-bold">{e.rules}</h2>
            <p className="whitespace-pre-wrap" lang={ev.text_locale}>
              {ev.rules}
            </p>
          </>
        )}
      </Card>

      {ev.state === "published" && (
        <section id="take-part" className="flex flex-col gap-3">
          {error && (
            <p role="alert" className="font-semibold text-danger">
              {errors[error] ?? errors.failed}
            </p>
          )}
          {q.entered === "1" && (
            <p role="status" className="rounded-2xl border-s-4 border-success bg-white p-3 font-semibold">
              ✓ {e.entryOk}
            </p>
          )}
          {!user ? (
            <Link href={`/${locale}/sign-in`} className={`${button} inline-flex items-center`}>
              {e.signIn}
            </Link>
          ) : !ev.registered ? (
            <div className="flex flex-wrap gap-2">
              {ev.members_only && !isMember ? (
                <form action={joinEventClub}>
                  {hidden}
                  <input type="hidden" name="club" value={ev.club_slug} />
                  <button type="submit" className={button}>
                    {e.joinClub}
                  </button>
                </form>
              ) : (
                open && (
                  <form action={registerForEvent}>
                    {hidden}
                    <button type="submit" className={button}>
                      {e.register}
                    </button>
                  </form>
                )
              )}
            </div>
          ) : (
            <>
              <p className="font-semibold">✓ {e.registered}</p>
              {!open ? (
                <p className="text-muted">{e.closed}</p>
              ) : !started ? (
                <p className="text-muted">{e.notOpenYet}</p>
              ) : (
                <form action={submitEventEntry} className="flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
                  {hidden}
                  <SectionTitle>{e.submitTitle}</SectionTitle>
                  <p className="text-sm text-muted">{e.submitHelp}</p>
                  {catches.length === 0 ? (
                    <p>{e.noCatches}</p>
                  ) : (
                    <>
                      <label className="flex flex-col gap-2">
                        <span className="text-sm font-semibold text-muted">{e.chooseCatch}</span>
                        <select
                          name="catch"
                          required
                          className="min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-4"
                        >
                          {catches.map((c) => (
                            <option key={c.id} value={c.id}>
                              {[
                                c.species_name ?? c.species_note ?? "—",
                                c.weight_g != null ? fill(t.organiserPortal.grams, { value: c.weight_g }) : null,
                                c.length_mm != null ? fill(t.organiserPortal.mm, { value: c.length_mm }) : null,
                                when.format(new Date(c.caught_at)),
                              ]
                                .filter(Boolean)
                                .join(" · ")}
                            </option>
                          ))}
                        </select>
                      </label>
                      <button type="submit" className={button}>
                        {e.submit}
                      </button>
                    </>
                  )}
                </form>
              )}
            </>
          )}
        </section>
      )}

      {entries.length > 0 && (
        <section aria-labelledby="mine-t" className="flex flex-col gap-2">
          <SectionTitle>
            <span id="mine-t">{e.myEntries}</span>
          </SectionTitle>
          <ul className="flex flex-col gap-2">
            {entries.map((x) => (
              <li key={x.id}>
                <Card>
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-semibold">
                      {[
                        x.species_name ?? "—",
                        x.weight_g != null ? fill(t.organiserPortal.grams, { value: x.weight_g }) : null,
                        x.length_mm != null ? fill(t.organiserPortal.mm, { value: x.length_mm }) : null,
                      ]
                        .filter(Boolean)
                        .join(" · ")}
                    </span>
                    <span className="text-sm text-muted">{reviewStates[x.review_state] ?? x.review_state}</span>
                  </div>
                  {x.review_reason && <p className="text-sm">{x.review_reason}</p>}
                  {x.review_state === "pending" && (
                    <form action={withdrawEventEntry} className="mt-2">
                      {hidden}
                      <input type="hidden" name="entry" value={x.id} />
                      <button type="submit" className={plain}>
                        {e.withdraw}
                      </button>
                    </form>
                  )}
                </Card>
              </li>
            ))}
          </ul>
        </section>
      )}

      {ev.state === "results" && (
        <section aria-labelledby="results-t" className="flex flex-col gap-2">
          <SectionTitle>
            <span id="results-t">{e.results}</span>
          </SectionTitle>
          <table className="overflow-hidden rounded-card bg-white shadow-soft">
            <thead>
              <tr className="text-sm text-muted">
                <th className="px-4 py-2 text-start">{e.rank}</th>
                <th className="px-4 py-2 text-start">{e.angler}</th>
                <th className="px-4 py-2 text-start">{e.score}</th>
                <th className="px-4 py-2 text-start">{e.catches}</th>
              </tr>
            </thead>
            <tbody>
              {results.map((r) => (
                <tr key={r.rank} className={`border-t border-neutral-100 ${r.is_me ? "font-bold" : ""}`}>
                  <td className="px-4 py-2">{r.rank}</td>
                  <td className="px-4 py-2">{r.is_me ? e.you : (r.display_name ?? e.angler)}</td>
                  <td className="px-4 py-2">{score(Number(r.score))}</td>
                  <td className="px-4 py-2">{r.catches}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </section>
      )}
    </>
  );
}
