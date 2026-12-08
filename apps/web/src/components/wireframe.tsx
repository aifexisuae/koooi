import Link from "next/link";
import type { ReactNode } from "react";

import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import { LanguageSwitch } from "./language-switch";

/** Portal wireframe shell: title, notice, section links (doc 04 §5–6). */
export function PortalShell({
  locale,
  t,
  title,
  sections,
  children,
}: {
  locale: Locale;
  t: Messages;
  title: string;
  sections: { id: string; label: string }[];
  children: ReactNode;
}) {
  return (
    <div className="flex flex-1 flex-col">
      <header className="border-b border-neutral-100 bg-surface">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-2 px-4 py-2">
          <div className="flex flex-wrap items-center gap-3">
            <Link
              href={`/${locale}`}
              className="inline-flex min-h-12 items-center text-xl font-bold text-primary"
            >
              Koooi
            </Link>
            <h1 className="text-lg font-semibold">{title}</h1>
            <span className="rounded border border-dashed border-muted px-2 text-xs text-muted">
              {t.wire.badge}
            </span>
          </div>
          <LanguageSwitch
            locale={locale}
            label={t.nav.language}
            names={t.languages}
          />
        </div>
      </header>
      <div className="mx-auto grid w-full max-w-6xl flex-1 gap-6 px-4 py-6 md:grid-cols-[12rem_1fr]">
        <nav aria-label={t.wire.sections}>
          <ul className="flex gap-1 overflow-x-auto md:sticky md:top-4 md:flex-col">
            {sections.map((s) => (
              <li key={s.id}>
                <a
                  href={`#${s.id}`}
                  className="inline-flex min-h-12 items-center whitespace-nowrap rounded px-3 hover:bg-teal-100"
                >
                  {s.label}
                </a>
              </li>
            ))}
          </ul>
        </nav>
        <main id="main" className="flex min-w-0 flex-col gap-6">
          <p className="rounded-lg border border-dashed border-line bg-sand-50 p-3 text-sm">
            {t.wire.notice}
          </p>
          {children}
        </main>
      </div>
    </div>
  );
}

export function WireSection({
  id,
  title,
  children,
}: {
  id: string;
  title: string;
  children: ReactNode;
}) {
  return (
    <section
      id={id}
      aria-labelledby={`${id}-title`}
      className="scroll-mt-4 rounded-card border border-line bg-background p-4"
    >
      <h2 id={`${id}-title`} className="mb-3 text-lg font-bold">
        {title}
      </h2>
      {children}
    </section>
  );
}

/** Read-only field showing what the form will ask for. */
export function WireField({
  label,
  value,
}: {
  label: string;
  value: string;
}) {
  return (
    <label className="flex flex-col gap-1 text-sm">
      <span className="text-muted">{label}</span>
      <input
        readOnly
        value={value}
        className="min-h-12 rounded border border-line bg-neutral-100 px-3"
      />
    </label>
  );
}

export function WireButton({
  children,
  t,
  primary = false,
}: {
  children: ReactNode;
  t: Messages;
  primary?: boolean;
}) {
  return (
    <button
      type="button"
      disabled
      title={t.wire.disabled}
      className={`min-h-12 cursor-not-allowed rounded px-4 font-semibold opacity-70 ${
        primary ? "bg-primary text-on-primary" : "border border-line"
      }`}
    >
      {children}
    </button>
  );
}

export function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-lg bg-surface p-3 text-center">
      <div className="text-2xl font-bold">{value}</div>
      <div className="text-sm text-muted">{label}</div>
    </div>
  );
}
