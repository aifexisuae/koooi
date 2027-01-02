import type { Metadata } from "next";
import Link from "next/link";

import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { contactEmail } from "@/lib/site";

/**
 * Version shown on the legal pages. Keep in step with the config keys
 * legal.terms_version and legal.privacy_version, which decide when people
 * are asked to accept again.
 */
export const LEGAL_VERSION = "2026-12";

type Doc = "privacy" | "terms" | "community" | "deletion";

export async function legalMetadata(doc: Doc): Promise<Metadata> {
  const t = await getMessages();
  // Drafts until counsel has reviewed them: keep them out of search results.
  return { title: t.legal[doc].title, robots: { index: false } };
}

const links: { doc: Doc; path: string; label: (t: Messages) => string }[] = [
  { doc: "privacy", path: "privacy", label: (t) => t.site.privacy },
  { doc: "terms", path: "terms", label: (t) => t.site.terms },
  { doc: "community", path: "community-rules", label: (t) => t.site.communityRules },
  { doc: "deletion", path: "delete-account", label: (t) => t.legal.deletion.title },
];

/** Links to every legal page; the current one is marked. */
export async function LegalNav({ current }: { current?: Doc }) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <nav aria-label={t.site.legal} className="flex flex-wrap gap-2 text-sm">
      {links.map((l) => (
        <Link
          key={l.doc}
          href={`/${locale}/legal/${l.path}`}
          aria-current={l.doc === current ? "page" : undefined}
          className={
            l.doc === current
              ? "rounded-full bg-primary px-3 py-1 font-semibold text-on-primary"
              : "rounded-full border border-neutral-200 px-3 py-1"
          }
        >
          {l.label(t)}
        </Link>
      ))}
    </nav>
  );
}

/** Shared layout for the legal pages. */
export async function LegalDocument({ doc }: { doc: Doc }) {
  const t = await getMessages();
  const d = t.legal[doc];
  return (
    <article className="flex max-w-2xl flex-col gap-5">
      <LegalNav current={doc} />
      <header className="flex flex-col gap-2">
        <h1 className="text-3xl font-bold">{d.title}</h1>
        <p className="text-sm text-muted">
          {t.legal.version.replace("{version}", LEGAL_VERSION)}
        </p>
        <p
          role="note"
          className="rounded-card border border-sun-200 bg-white p-4 text-sm"
        >
          {t.legal.draftNotice}
        </p>
        <p>{d.intro}</p>
      </header>
      {d.sections.map((s, i) => (
        <section key={i} aria-labelledby={`legal-${i}`} className="flex flex-col gap-1">
          <h2 id={`legal-${i}`} className="text-xl font-semibold">
            {s.h}
          </h2>
          <p className="leading-relaxed">{s.p}</p>
        </section>
      ))}
      {contactEmail && (
        <p>
          {t.legal.email}{" "}
          <a className="underline" href={`mailto:${contactEmail}`}>
            <bdi dir="ltr">{contactEmail}</bdi>
          </a>
        </p>
      )}
      <p className="text-muted">{t.legal.contact}</p>
    </article>
  );
}
