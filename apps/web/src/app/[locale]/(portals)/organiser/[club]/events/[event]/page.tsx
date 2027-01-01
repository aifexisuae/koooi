import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { Check, Field, MerchantFrame, card, field, plainButton, primaryButton } from "../../../../merchant/frame";
import { moveEvent, publishResults, reviewEntry, saveEvent } from "../../../actions";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.organiserPortal.title };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const LANGS = ["ml", "en", "hi", "ar"] as const;
const WATERS = ["backwater", "river", "sea", "reservoir", "pond", "lake", "canal"] as const;
const SUBMIT_HOURS = 12;

type Texts = Partial<Record<(typeof LANGS)[number], { title?: string; rules?: string | null }>>;

/** Event editor, entry review and results for organisers (FR-09). */
export default async function EventPage({ params, searchParams }: PageProps<"/[locale]/organiser/[club]/events/[event]">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.organiserPortal.title}</h1>}>
        <EventEditor params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

/** Request time (this page is rendered per request). */
function currentTime() {
  return Date.now();
}

/** datetime-local value in India time (the pilot region's zone). */
function local(iso: string | null | undefined, fallbackHours: number) {
  const d = iso ? new Date(iso) : new Date(Date.now() + fallbackHours * 3600000);
  const ist = new Date(d.getTime() + 330 * 60000);
  return ist.toISOString().slice(0, 16);
}

async function EventEditor({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/organiser/[club]/events/[event]">["params"];
  searchParams: PageProps<"/[locale]/organiser/[club]/events/[event]">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.organiserPortal;
  await requireUser(locale);
  const { club: clubId, event: eventParam } = await params;
  if (!UUID.test(clubId) || (eventParam !== "new" && !UUID.test(eventParam))) notFound();
  const supabase = await createClient();
  const { data: details } = await supabase.rpc("club_details", { p_club: clubId });
  const club = details?.[0];
  if (!club) notFound();
  const [eventsRes, speciesRes, regionsRes] = await Promise.all([
    eventParam === "new" ? Promise.resolve({ data: [] }) : supabase.rpc("club_events", { p_club: clubId }),
    supabase.rpc("list_species", { p_locale: locale }),
    supabase.rpc("list_regions", { p_locale: locale }),
  ]);
  const event = eventParam === "new" ? null : (eventsRes.data ?? []).find((e) => e.id === eventParam);
  if (eventParam !== "new" && !event) notFound();
  const [queueRes, rankingRes] = event
    ? await Promise.all([
        supabase.rpc("event_review_queue", { p_event: event.id }),
        supabase.rpc("event_ranking_preview", { p_event: event.id }),
      ])
    : [{ data: [] }, { data: [] }];
  const queue = queueRes.data ?? [];
  const ranking = rankingRes.data ?? [];
  const species = speciesRes.data ?? [];
  const districts = (regionsRes.data ?? []).filter((r) => r.level === "district");
  const texts = (event?.texts ?? {}) as Texts;
  const q = await searchParams;
  const error = typeof q.error === "string" ? q.error : undefined;
  const now = currentTime();
  const editable = !event || event.state === "draft" || (event.state === "published" && new Date(event.starts_at).getTime() > now);
  const closesAt = event ? new Date(event.ends_at).getTime() + SUBMIT_HOURS * 3600000 : 0;
  const eventStates = m.eventStates as Record<string, string>;
  const reviewStates = m.reviewStates as Record<string, string>;
  const waterTypes = m.waterTypes as Record<string, string>;
  const scorings = m.scorings as Record<string, string>;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Kolkata" });
  const score = (v: number) =>
    event?.scoring === "heaviest"
      ? fill(m.grams, { value: v })
      : event?.scoring === "longest"
        ? fill(m.mm, { value: v })
        : String(v);
  const hidden = (
    <>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="club" value={club.id} />
      {event && <input type="hidden" name="event" value={event.id} />}
    </>
  );

  return (
    <div className="flex flex-col gap-8">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/organiser/${club.id}#events`} className="text-sm font-semibold text-primary underline">
          {club.name}
        </Link>
        <h1 className="text-3xl font-extrabold">{event ? event.title : m.newEvent}</h1>
        {event && <p className="text-muted">{eventStates[event.state] ?? event.state}</p>}
        {error && (
          <p role="alert" className="font-semibold text-danger">
            {error === "publish"
              ? m.publishError
              : error === "review"
                ? m.reviewError
                : error === "results"
                  ? m.resultsError
                  : error === "locked"
                    ? m.editLocked
                    : m.formError}
          </p>
        )}
        {club.state !== "verified" && <p className="text-sm text-muted">{m.notVerifiedYet}</p>}
      </header>

      {event && (event.state === "draft" || event.state === "published") && (
        <div className="flex flex-wrap gap-2">
          {event.state === "draft" && (
            <form action={moveEvent}>
              {hidden}
              <input type="hidden" name="state" value="published" />
              <button type="submit" className={primaryButton}>
                {m.publish}
              </button>
            </form>
          )}
          <form action={moveEvent}>
            {hidden}
            <input type="hidden" name="state" value="cancelled" />
            <button type="submit" className={plainButton}>
              {m.cancelEvent}
            </button>
          </form>
        </div>
      )}

      {editable ? (
        <form action={saveEvent} className="flex flex-col gap-6">
          {hidden}
          <input type="hidden" name="tz" value="+05:30" />
          <p className="text-sm text-muted">{m.publishNeeds}</p>
          <div className="grid gap-4 lg:grid-cols-2">
            {LANGS.map((l) => (
              <fieldset key={l} className={card} lang={l} dir={l === "ar" ? "rtl" : "ltr"}>
                <legend className="px-1 text-sm font-bold">{t.languages[l]}</legend>
                <Field label={fill(m.titleIn, { lang: t.languages[l] })}>
                  <input
                    name={`title_${l}`}
                    minLength={3}
                    maxLength={100}
                    defaultValue={texts[l]?.title ?? ""}
                    className={field}
                  />
                </Field>
                <Field label={fill(m.rulesIn, { lang: t.languages[l] })}>
                  <textarea name={`rules_${l}`} maxLength={4000} rows={3} defaultValue={texts[l]?.rules ?? ""} className={field} />
                </Field>
              </fieldset>
            ))}
          </div>
          <div className={card}>
            <div className="grid gap-3 md:grid-cols-2">
              <Field label={m.startsAt}>
                <input
                  type="datetime-local"
                  name="starts_at"
                  required
                  defaultValue={local(event?.starts_at, 24)}
                  className={field}
                  dir="ltr"
                />
              </Field>
              <Field label={m.endsAt}>
                <input
                  type="datetime-local"
                  name="ends_at"
                  required
                  defaultValue={local(event?.ends_at, 30)}
                  className={field}
                  dir="ltr"
                />
              </Field>
              <Field label={m.district}>
                <select name="district" required defaultValue={event?.region_code ?? club.region_code} className={field}>
                  {districts.map((d) => (
                    <option key={d.code} value={d.code}>
                      {d.name}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={m.scoring}>
                <select name="scoring" defaultValue={event?.scoring ?? "heaviest"} className={field}>
                  {(["heaviest", "longest", "count"] as const).map((s) => (
                    <option key={s} value={s}>
                      {scorings[s]}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={m.maxEntries}>
                <input
                  type="number"
                  name="max_entries"
                  min={1}
                  max={20}
                  defaultValue={event?.max_entries ?? 3}
                  className={field}
                  dir="ltr"
                />
              </Field>
              <Field label={m.sponsor}>
                <input name="sponsor" maxLength={80} defaultValue={event?.sponsor_name ?? ""} className={field} />
              </Field>
            </div>
            <p className="text-sm text-muted">{m.timesNote}</p>
            <Check name="members_only" label={m.membersOnly} defaultChecked={event?.members_only ?? false} />
          </div>
          <fieldset className={card}>
            <legend className="px-1 text-sm font-bold">{m.waters}</legend>
            <p className="text-sm text-muted">{m.watersHelp}</p>
            <div className="flex flex-wrap gap-x-4">
              {WATERS.map((w) => (
                <label key={w} className="flex min-h-12 items-center gap-2">
                  <input
                    type="checkbox"
                    name="waters"
                    value={w}
                    defaultChecked={event?.water_types.includes(w) ?? false}
                    className="h-5 w-5"
                  />
                  {waterTypes[w]}
                </label>
              ))}
            </div>
          </fieldset>
          <fieldset className={card}>
            <legend className="px-1 text-sm font-bold">{m.species}</legend>
            <p className="text-sm text-muted">{m.speciesHelp}</p>
            <div className="grid gap-x-4 sm:grid-cols-2 lg:grid-cols-3">
              {species.map((s) => (
                <label key={s.slug} className="flex min-h-12 items-center gap-2">
                  <input
                    type="checkbox"
                    name="species"
                    value={s.slug}
                    defaultChecked={event?.species_slugs.includes(s.slug) ?? false}
                    className="h-5 w-5"
                  />
                  {s.common_name}
                </label>
              ))}
            </div>
          </fieldset>
          <div className="flex flex-wrap gap-2">
            <button type="submit" className={plainButton}>
              {m.saveDraft}
            </button>
            {(!event || event.state === "draft") && (
              <button type="submit" name="publish" value="1" className={primaryButton}>
                {m.saveAndPublish}
              </button>
            )}
          </div>
        </form>
      ) : (
        event && (
          <div className={card}>
            <p className="text-sm text-muted">{m.editLocked}</p>
            <p>
              {when.format(new Date(event.starts_at))} – {when.format(new Date(event.ends_at))} ·{" "}
              {scorings[event.scoring] ?? event.scoring}
              {event.sponsor_name ? ` · ${event.sponsor_name}` : ""}
            </p>
          </div>
        )
      )}

      {event && event.state !== "draft" && (
        <section id="review" aria-labelledby="review-t" className="flex flex-col gap-3">
          <h2 id="review-t" className="text-xl font-extrabold">
            {m.review}
          </h2>
          {queue.length === 0 ? (
            <p className="text-muted">{m.noEntries}</p>
          ) : (
            <ul className="flex flex-col gap-3">
              {queue.map((x) => {
                const flags = [
                  x.flag_outside && m.flagOutside,
                  x.flag_late_log && m.flagLate,
                  x.flag_duplicate && m.flagDuplicate,
                  x.edited_at && m.flagEdited,
                ].filter(Boolean) as string[];
                return (
                  <li key={x.id} className={card}>
                    <div className="flex flex-wrap items-baseline justify-between gap-2">
                      <span className="font-semibold">
                        {x.entrant_name ?? m.angler} · {x.species_name ?? "—"}
                      </span>
                      <span className="text-sm text-muted">{reviewStates[x.review_state] ?? x.review_state}</span>
                    </div>
                    <p className="text-sm">
                      {[
                        x.weight_g != null ? fill(m.grams, { value: x.weight_g }) : null,
                        x.length_mm != null ? fill(m.mm, { value: x.length_mm }) : null,
                        fill(m.caught, { time: when.format(new Date(x.caught_at)) }),
                        fill(m.photos, { count: x.photos }),
                      ]
                        .filter(Boolean)
                        .join(" · ")}
                    </p>
                    {x.photos > 0 && (
                      <ul className="flex flex-wrap gap-2" aria-label={fill(m.photos, { count: x.photos })}>
                        {Array.from({ length: Math.min(x.photos, 6) }, (_, i) => (
                          <li key={i}>
                            <a href={`/api/organiser/entry-photo/${x.id}/${i}`} target="_blank" rel="noopener">
                              {/* Re-encoded on the server without location data; not a static asset. */}
                              {/* eslint-disable-next-line @next/next/no-img-element */}
                              <img
                                src={`/api/organiser/entry-photo/${x.id}/${i}`}
                                alt={fill(m.photoAlt, { n: i + 1, name: x.entrant_name ?? m.angler })}
                                loading="lazy"
                                className="h-28 w-28 rounded-xl border border-neutral-200 object-cover"
                              />
                            </a>
                          </li>
                        ))}
                      </ul>
                    )}
                    {flags.length === 0 ? (
                      <p className="text-sm text-muted">{m.noFlags}</p>
                    ) : (
                      <ul className="flex flex-wrap gap-2">
                        {flags.map((f) => (
                          <li key={f} className="rounded-full bg-amber-100 px-3 py-1 text-sm font-semibold">
                            ⚠ {f}
                          </li>
                        ))}
                      </ul>
                    )}
                    {x.review_reason && <p className="text-sm">{x.review_reason}</p>}
                    {x.is_mine ? (
                      <p className="text-sm text-muted">{m.yourEntry}</p>
                    ) : (
                      event.state === "published" && (
                        <form action={reviewEntry} className="flex flex-col gap-2 md:flex-row md:items-end">
                          {hidden}
                          <input type="hidden" name="entry" value={x.id} />
                          <Field label={m.reason}>
                            <input name="reason" maxLength={300} className={field} />
                          </Field>
                          <button type="submit" name="state" value="accepted" className={primaryButton}>
                            {m.accept}
                          </button>
                          <button type="submit" name="state" value="rejected" className={plainButton}>
                            {m.reject}
                          </button>
                        </form>
                      )
                    )}
                  </li>
                );
              })}
            </ul>
          )}
        </section>
      )}

      {event && event.state !== "draft" && (
        <section id="results" aria-labelledby="results-t" className="flex flex-col gap-3">
          <h2 id="results-t" className="text-xl font-extrabold">
            {m.results}
          </h2>
          {event.state === "results" ? (
            <p role="status" className="font-semibold">
              ✓ {m.resultsPublished}
            </p>
          ) : (
            <p className="text-sm text-muted">{m.preview}</p>
          )}
          {ranking.length === 0 ? (
            <p className="text-muted">{m.noRanking}</p>
          ) : (
            <table className="overflow-hidden rounded-card bg-white text-start shadow-soft">
              <thead>
                <tr className="text-sm text-muted">
                  <th className="px-4 py-2 text-start">{m.rank}</th>
                  <th className="px-4 py-2 text-start">{m.angler}</th>
                  <th className="px-4 py-2 text-start">{m.score}</th>
                  <th className="px-4 py-2 text-start">{m.catches}</th>
                </tr>
              </thead>
              <tbody>
                {ranking.map((r) => (
                  <tr key={r.rank} className="border-t border-neutral-100">
                    <td className="px-4 py-2 font-bold">{r.rank}</td>
                    <td className="px-4 py-2">{r.display_name ?? m.angler}</td>
                    <td className="px-4 py-2">{score(Number(r.score))}</td>
                    <td className="px-4 py-2">{r.catches}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
          {event.state === "published" && (
            <>
              <p className="text-sm text-muted">{m.resultsWait}</p>
              {now > closesAt && (
                <form action={publishResults}>
                  {hidden}
                  <button type="submit" className={primaryButton}>
                    {m.publishResults}
                  </button>
                </form>
              )}
            </>
          )}
        </section>
      )}
    </div>
  );
}
