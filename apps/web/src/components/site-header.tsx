import Link from "next/link";

import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import { LanguageSwitch } from "./language-switch";

export function SiteHeader({ locale, t }: { locale: Locale; t: Messages }) {
  const links = [
    { href: `/${locale}`, label: t.site.today },
    { href: `/${locale}/spots`, label: t.site.spots },
    { href: `/${locale}/species`, label: t.site.species },
    { href: `/${locale}/community`, label: t.site.community },
    { href: `/${locale}/shops`, label: t.site.shops },
    { href: `/${locale}/settings`, label: t.site.settings },
  ];
  return (
    <header className="on-primary bg-linear-to-r from-blue-700 to-aqua-700 text-on-primary">
      <a
        href="#main"
        className="sr-only focus:not-sr-only focus:absolute focus:start-2 focus:top-2 focus:rounded focus:bg-background focus:p-3 focus:text-primary"
      >
        {t.site.skipToContent}
      </a>
      <div className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-2 px-4 py-2">
        <Link
          href={`/${locale}`}
          className="inline-flex min-h-12 items-center text-2xl font-bold"
        >
          Koooi
        </Link>
        <LanguageSwitch
          locale={locale}
          label={t.nav.language}
          names={t.languages}
        />
      </div>
      <nav aria-label={t.site.mainNav} className="mx-auto max-w-5xl px-2">
        <ul className="flex gap-1 overflow-x-auto">
          {links.map((l) => (
            <li key={l.href}>
              <Link
                href={l.href}
                className="inline-flex min-h-12 items-center whitespace-nowrap rounded px-3 font-medium hover:bg-blue-900/40"
              >
                {l.label}
              </Link>
            </li>
          ))}
        </ul>
      </nav>
    </header>
  );
}

export function SiteFooter({ locale, t }: { locale: Locale; t: Messages }) {
  return (
    <footer className="mt-12 border-t border-neutral-100 bg-surface">
      <div className="mx-auto flex max-w-5xl flex-col gap-2 px-4 py-6 text-sm text-muted">
        <p>{t.site.getApp}</p>
        <p>
          {t.site.portals}:{" "}
          <Link className="underline" href={`/${locale}/merchant`}>
            {t.portal.merchantTitle}
          </Link>{" "}
          ·{" "}
          <Link className="underline" href={`/${locale}/organiser`}>
            {t.portal.organiserTitle}
          </Link>
        </p>
        <p>{t.site.footerNote}</p>
      </div>
    </footer>
  );
}
