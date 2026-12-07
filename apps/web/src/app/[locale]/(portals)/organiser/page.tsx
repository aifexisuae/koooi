import type { Metadata } from "next";

import {
  PortalShell,
  WireButton,
  WireField,
  WireSection,
} from "@/components/wireframe";
import { SpeciesTile } from "@/components/ui";
import { getLocale, getMessages } from "@/i18n/messages";
import { events, speciesById, tx } from "@/prototype/data";
import { fill, fmtDateLong, fmtTime } from "@/prototype/format";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.portal.organiserTitle };
}

const entries = [
  { id: "x1", angler: "Anu K.", species: "pearl-spot", cm: 23, at: "2026-12-20T07:05:00+05:30", flags: [] as string[] },
  { id: "x2", angler: "Vivek R.", species: "pearl-spot", cm: 26, at: "2026-12-20T05:41:00+05:30", flags: ["outside"] },
  { id: "x3", angler: "Fathima N.", species: "flathead-mullet", cm: 31, at: "2026-12-20T08:20:00+05:30", flags: ["duplicate"] },
];

/** Club organiser portal wireframe (doc 04 §6): Phase 4C builds it. */
export default async function OrganiserPortal() {
  const locale = await getLocale();
  const t = await getMessages();
  const o = t.organiser;
  return (
    <PortalShell
      locale={locale}
      t={t}
      title={t.portal.organiserTitle}
      sections={[
        { id: "verification", label: o.verification },
        { id: "events", label: o.events },
        { id: "builder", label: o.builder },
        { id: "review", label: o.review },
        { id: "results", label: o.results },
      ]}
    >
      <WireSection id="verification" title={o.verification}>
        <p>
          <span className="me-2 rounded-full bg-blue-100 px-2 text-sm">
            ✓ {t.wire.approved}
          </span>
          {o.verificationBody}
        </p>
      </WireSection>

      <WireSection id="events" title={o.events}>
        <ul className="flex flex-col gap-2">
          {events.map((e) => (
            <li
              key={e.id}
              className="flex flex-wrap items-center justify-between gap-2 rounded-lg bg-surface p-3"
            >
              <span className="font-semibold">{tx(locale, e.title)}</span>
              <span className="text-sm text-muted">
                {fmtDateLong(locale, e.startsAt)} ·{" "}
                {fill(t.communityPage.entries, { count: e.entries })}
              </span>
            </li>
          ))}
        </ul>
      </WireSection>

      <WireSection id="builder" title={o.builder}>
        <div className="grid gap-3 sm:grid-cols-2">
          <WireField label={o.eventTitle} value="Pearl spot catch and release day" />
          <WireField label={o.dates} value="2026-12-20 06:00 – 10:00" />
          <WireField label={o.species} value="Pearl spot (കരിമീൻ)" />
          <WireField label={o.waters} value="Vembanad (Kottayam)" />
          <WireField label={o.scoring} value={o.scoringValue} />
          <WireField label={o.sponsors} value="Cochin Tackle House" />
        </div>
        <div className="mt-3 flex flex-wrap gap-2">
          <WireButton t={t}>{t.wire.save}</WireButton>
          <WireButton t={t} primary>
            {t.wire.publish}
          </WireButton>
        </div>
      </WireSection>

      <WireSection id="review" title={o.review}>
        <p className="mb-3 text-sm text-muted">
          {fill(o.pendingCount, { count: entries.length })}
        </p>
        <ul className="grid gap-3 lg:grid-cols-3">
          {entries.map((x) => {
            const sp = speciesById(x.species)!;
            return (
              <li key={x.id} className="rounded-card bg-surface p-3">
                <SpeciesTile species={sp} size="lg" />
                <p className="mt-2 font-semibold">
                  <bdi>{x.angler}</bdi> · {tx(locale, sp.common)} ·{" "}
                  <bdi dir="ltr">{x.cm} cm</bdi>
                </p>
                <p className="text-sm text-muted">
                  {fill(o.captured, { time: fmtTime(locale, x.at) })}
                </p>
                <ul className="my-2 text-sm">
                  {x.flags.length === 0 && (
                    <li className="text-success">✓ {o.noFlags}</li>
                  )}
                  {x.flags.includes("outside") && (
                    <li className="text-warning">⚠ {o.flagOutside}</li>
                  )}
                  {x.flags.includes("duplicate") && (
                    <li className="text-warning">⚠ {o.flagDuplicate}</li>
                  )}
                </ul>
                <div className="flex flex-wrap gap-2">
                  <WireButton t={t} primary>
                    {o.accept}
                  </WireButton>
                  <WireButton t={t}>{o.reject}</WireButton>
                </div>
              </li>
            );
          })}
        </ul>
      </WireSection>

      <WireSection id="results" title={o.results}>
        <p className="mb-3">{o.resultsBody}</p>
        <WireButton t={t} primary>
          {t.wire.publish}
        </WireButton>
      </WireSection>
    </PortalShell>
  );
}
