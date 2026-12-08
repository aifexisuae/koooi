import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { Field, MerchantFrame, card, field, plainButton, primaryButton } from "../../merchant/frame";
import { createClubInvite, setClubMember, updateClub } from "../actions";
import { InviteButton } from "./invite-button";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.organiserPortal.title };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** One club: status, events, members and invites, profile (FR-09). */
export default async function ClubPage({ params, searchParams }: PageProps<"/[locale]/organiser/[club]">) {
  if (!authEnabled) notFound();
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <MerchantFrame locale={locale} t={t}>
      <Suspense fallback={<h1 className="text-3xl font-extrabold">{t.organiserPortal.title}</h1>}>
        <Club params={params} searchParams={searchParams} />
      </Suspense>
    </MerchantFrame>
  );
}

async function Club({
  params,
  searchParams,
}: {
  params: PageProps<"/[locale]/organiser/[club]">["params"];
  searchParams: PageProps<"/[locale]/organiser/[club]">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const m = t.organiserPortal;
  await requireUser(locale);
  const { club: clubId } = await params;
  if (!UUID.test(clubId)) notFound();
  const supabase = await createClient();
  const { data: details } = await supabase.rpc("club_details", { p_club: clubId });
  const club = details?.[0];
  if (!club) notFound();
  const isOwner = club.role === "owner";
  const [eventsRes, membersRes, regionsRes] = await Promise.all([
    supabase.rpc("club_events", { p_club: clubId }),
    supabase.rpc("club_member_list", { p_club: clubId }),
    isOwner ? supabase.rpc("list_regions", { p_locale: locale }) : Promise.resolve({ data: null }),
  ]);
  const events = eventsRes.data ?? [];
  const members = membersRes.data ?? [];
  const districts = (regionsRes.data ?? []).filter((r) => r.level === "district");
  const q = await searchParams;
  const error = typeof q.error === "string" ? q.error : undefined;
  const states = m.states as Record<string, string>;
  const roles = m.roles as Record<string, string>;
  const eventStates = m.eventStates as Record<string, string>;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Kolkata" });
  const me = members.find((x) => x.is_me);

  return (
    <div className="flex flex-col gap-8">
      <header className="flex flex-col gap-1">
        <Link href={`/${locale}/organiser`} className="text-sm font-semibold text-primary underline">
          {m.back}
        </Link>
        <h1 className="text-3xl font-extrabold">{club.name}</h1>
        <p className="text-muted">
          {roles[club.role] ?? club.role} · {states[club.state] ?? club.state} ·{" "}
          {fill(m.membersCount, { count: club.members })}
        </p>
        {club.state_reason && club.state !== "verified" && (
          <p className="text-sm">{fill(m.note, { reason: club.state_reason })}</p>
        )}
        {club.state !== "verified" && <p className="text-sm text-muted">{m.notVerifiedYet}</p>}
        {(error === "form" || error === "owner") && (
          <p role="alert" className="font-semibold text-danger">
            {error === "owner" ? m.ownerNeeded : m.formError}
          </p>
        )}
      </header>

      <section id="events" aria-labelledby="events-t" className="flex flex-col gap-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 id="events-t" className="text-xl font-extrabold">
            {m.events}
          </h2>
          <Link href={`/${locale}/organiser/${club.id}/events/new`} className={`${primaryButton} inline-flex items-center`}>
            {m.newEvent}
          </Link>
        </div>
        {events.length === 0 ? (
          <p className="text-muted">{m.noEvents}</p>
        ) : (
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {events.map((e) => (
              <li key={e.id} className="border-t border-neutral-100 first:border-t-0">
                <Link
                  href={`/${locale}/organiser/${club.id}/events/${e.id}`}
                  className="flex flex-wrap items-center justify-between gap-2 px-4 py-3 hover:bg-neutral-50"
                >
                  <span className="font-semibold">{e.title}</span>
                  <span className="text-sm text-muted">
                    {eventStates[e.state] ?? e.state} · {when.format(new Date(e.starts_at))} · {m.registrations}{" "}
                    {e.registrations} · {m.toReview} {e.pending} · {m.accepted} {e.accepted}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>

      <section id="members" aria-labelledby="members-t" className="flex flex-col gap-3">
        <h2 id="members-t" className="text-xl font-extrabold">
          {m.members}
        </h2>
        <ul className="overflow-hidden rounded-card bg-white shadow-soft">
          {members.map((x) => (
            <li
              key={x.user_id}
              className="flex flex-wrap items-center justify-between gap-2 border-t border-neutral-100 px-4 py-3 first:border-t-0"
            >
              <span>
                <span className="font-semibold">{x.display_name ?? m.angler}</span>
                {x.is_me && <span className="text-muted"> ({m.you})</span>}
                <span className="text-sm text-muted"> · {roles[x.role] ?? x.role}</span>
              </span>
              {isOwner && !x.is_me && (
                <span className="flex flex-wrap gap-2">
                  {x.role !== "owner" && (
                    <form action={setClubMember}>
                      <input type="hidden" name="locale" value={locale} />
                      <input type="hidden" name="club" value={club.id} />
                      <input type="hidden" name="user" value={x.user_id} />
                      <input type="hidden" name="role" value={x.role === "organiser" ? "member" : "organiser"} />
                      <button type="submit" className={plainButton}>
                        {x.role === "organiser" ? m.makeMember : m.makeOrganiser}
                      </button>
                    </form>
                  )}
                  <form action={setClubMember}>
                    <input type="hidden" name="locale" value={locale} />
                    <input type="hidden" name="club" value={club.id} />
                    <input type="hidden" name="user" value={x.user_id} />
                    <button type="submit" className={plainButton}>
                      {m.remove}
                    </button>
                  </form>
                </span>
              )}
            </li>
          ))}
        </ul>
        {isOwner && (
          <div className={card}>
            <h3 className="font-bold">{m.invite}</h3>
            <InviteButton
              action={createClubInvite}
              club={club.id}
              locale={locale}
              labels={{ create: m.createInvite, shown: m.inviteShown, error: m.limit }}
            />
          </div>
        )}
        {me && (
          <form action={setClubMember}>
            <input type="hidden" name="locale" value={locale} />
            <input type="hidden" name="club" value={club.id} />
            <input type="hidden" name="user" value={me.user_id} />
            <input type="hidden" name="leaving" value="1" />
            <button type="submit" className={plainButton}>
              {m.leave}
            </button>
          </form>
        )}
      </section>

      {isOwner && (
        <section id="profile" aria-labelledby="profile-t" className="flex flex-col gap-3">
          <h2 id="profile-t" className="text-xl font-extrabold">
            {m.profile}
          </h2>
          <p className="text-sm text-muted">{m.renameNote}</p>
          <form action={updateClub} className={card}>
            <input type="hidden" name="locale" value={locale} />
            <input type="hidden" name="club" value={club.id} />
            <div className="grid gap-3 md:grid-cols-2">
              <Field label={m.name}>
                <input name="name" required minLength={2} maxLength={80} defaultValue={club.name} className={field} />
              </Field>
              <Field label={m.district}>
                <select name="district" required defaultValue={club.region_code} className={field}>
                  {districts.map((d) => (
                    <option key={d.code} value={d.code}>
                      {d.name}
                    </option>
                  ))}
                </select>
              </Field>
              <Field label={m.contact}>
                <input name="contact" maxLength={200} defaultValue={club.contact ?? ""} className={field} />
              </Field>
            </div>
            <Field label={m.about}>
              <textarea name="about" maxLength={1000} rows={3} defaultValue={club.about ?? ""} className={field} />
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
