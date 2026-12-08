import Link from "next/link";
import type { ReactNode } from "react";

import type { Messages } from "@/i18n/messages";
import type { Species } from "@/prototype/data";
import type { Locale } from "@/i18n/config";
import { tx } from "@/prototype/data";

export function SampleBadge({ t }: { t: Messages }) {
  return (
    <span className="inline-block rounded-full bg-sand-200 px-2 py-0.5 text-xs text-foreground">
      {t.proto.sample}
    </span>
  );
}

export function PrototypeNotice({ t }: { t: Messages }) {
  return (
    <p className="rounded-lg border border-sand-200 bg-sand-50 p-3 text-sm">
      <span aria-hidden="true">🧪 </span>
      {t.proto.notice}
    </p>
  );
}

export function Card({
  children,
  className = "",
}: {
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      className={`rounded-card border border-neutral-100 bg-surface p-4 ${className}`}
    >
      {children}
    </div>
  );
}

export function SectionTitle({
  children,
  href,
  linkText,
}: {
  children: ReactNode;
  href?: string;
  linkText?: string;
}) {
  return (
    <div className="mt-8 mb-3 flex items-baseline justify-between gap-4">
      <h2 className="text-xl font-bold">{children}</h2>
      {href && linkText && (
        <Link
          href={href}
          className="inline-flex min-h-12 items-center text-primary underline-offset-4 hover:underline"
        >
          {linkText}
        </Link>
      )}
    </div>
  );
}

/** Placeholder tile for a species photo until curated photos exist. */
export function SpeciesTile({
  species,
  size = "md",
}: {
  species: Species;
  size?: "md" | "lg";
}) {
  const box = size === "lg" ? "h-40 w-full" : "h-12 w-12 shrink-0";
  return (
    <div
      aria-hidden="true"
      className={`${box} flex items-center justify-center rounded-lg text-white`}
      style={{
        background: `linear-gradient(135deg, ${species.colour}, var(--k-secondary))`,
      }}
    >
      <span className={size === "lg" ? "text-6xl" : "text-xl"}>🐟</span>
    </div>
  );
}

/** Local name, Malayalam name and scientific name (doc 04 §3). */
export function SpeciesNames({
  species,
  locale,
}: {
  species: Species;
  locale: Locale;
}) {
  const second = locale === "ml" ? species.common.en : species.malayalam;
  return (
    <div className="min-w-0">
      <div className="font-semibold">{tx(locale, species.common)}</div>
      <div className="text-sm text-muted">
        <span lang={locale === "ml" ? "en" : "ml"}>{second}</span> ·{" "}
        <i lang="la">{species.scientific}</i>
      </div>
    </div>
  );
}
