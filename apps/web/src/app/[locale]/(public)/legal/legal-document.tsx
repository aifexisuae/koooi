import type { Metadata } from "next";
import Link from "next/link";

import { getLocale, getMessages, type Messages } from "@/i18n/messages";

/**
 * Version shown on the legal pages. Keep in step with the config keys
 * legal.terms_version and legal.privacy_version, which decide when people
 * are asked to accept again.
 */
export const LEGAL_VERSION = "2026-12";

type Doc = "privacy" | "terms" | "community";

export async function legalMetadata(doc: Doc): Promise<Metadata> {
  const t = await getMessages();
  // Drafts until counsel has reviewed them: keep them out of search results.
  return { title: t.legal[doc].title, robots: { index: false } };
}

const links: { doc: Doc; path: string; label: (t: Messages) => string }[] = [
  { doc: "privacy", path: "privacy", label: (t) => t.site.privacy },
  { doc: "terms", path: "terms", label: (t) => t.site.terms },
  { doc: "community", path: "community-rules", label: (t) => t.site.communityRules },
];

/** Shared layout for the privacy notice, terms of use and community rules. */
export async function LegalDocument({ doc }: { doc: Doc }) {
  const locale = await getLocale();
  const t = await getMessages();
  const d = t.legal[doc];
  return (
    <article className="flex max-w-2xl flex-col gap-5">
      <nav aria-label={t.site.legal} className="flex flex-wrap gap-2 text-sm">
        {links.map((l) => (
          <Link
            key={l.doc}
            href={`/${locale}/legal/${l.path}`}
            aria-current={l.doc === doc ? "page" : undefined}
            className={
              l.doc === doc
                ? "rounded-full bg-primary px-3 py-1 font-semibold text-on-primary"
                : "rounded-full border border-neutral-200 px-3 py-1"
            }
          >
            {l.label(t)}
          </Link>
        ))}
      </nav>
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
      <p className="text-muted">
        <Link className="underline" href={`/${locale}/support`}>
          {t.legal.contact}
        </Link>
      </p>
    </article>
  );
}
