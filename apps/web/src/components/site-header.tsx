import Link from "next/link";
import { Suspense } from "react";

import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";
import { Icon, Logo } from "./brand";
import { LanguageSwitch } from "./language-switch";
import { UnreadBadge } from "./unread-badge";

export function SiteHeader({ locale, t }: { locale: Locale; t: Messages }) {
  const links = [
    { href: `/${locale}`, label: t.site.today },
    { href: `/${locale}/spots`, label: t.site.spots },
    { href: `/${locale}/species`, label: t.site.species },
    { href: `/${locale}/learn`, label: t.site.learn },
    { href: `/${locale}/regulations`, label: t.site.regulations },
    { href: `/${locale}/community`, label: t.site.community },
    { href: `/${locale}/shops`, label: t.site.shops },
    { href: `/${locale}/settings`, label: t.site.settings },
  ];
  return (
    <header className="on-primary hero-gradient relative text-on-primary">
      <a
        href="#main"
        className="sr-only focus:not-sr-only focus:absolute focus:start-2 focus:top-2 focus:rounded focus:bg-background focus:p-3 focus:text-primary"
      >
        {t.site.skipToContent}
      </a>
      <div className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-2 px-4 pt-3">
        <Link href={`/${locale}`} className="inline-flex min-h-12 items-center">
          <Logo />
        </Link>
        <div className="flex flex-wrap items-center gap-2">
          <LanguageSwitch
            locale={locale}
            label={t.nav.language}
            names={t.languages}
          />
          <Link
            href={`/${locale}/account`}
            className="inline-flex min-h-12 min-w-12 items-center justify-center gap-2 rounded-2xl bg-white/15 px-3 font-semibold hover:bg-white/25 sm:px-4"
          >
            <Icon name="user" />
            <span className="sr-only sm:not-sr-only">{t.site.account}</span>
            <Suspense fallback={null}>
              <UnreadBadge label={t.site.unread} />
            </Suspense>
          </Link>
        </div>
      </div>
      <nav aria-label={t.site.mainNav} className="mx-auto max-w-5xl px-2 pb-3">
        <ul className="flex gap-1 overflow-x-auto">
          {links.map((l) => (
            <li key={l.href}>
              <Link
                href={l.href}
                className="inline-flex min-h-12 items-center whitespace-nowrap rounded-full px-4 font-semibold text-white/90 hover:bg-white/15 hover:text-white"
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
    <footer className="mt-12 border-t border-neutral-100 bg-white">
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
        <nav aria-label={t.site.legal}>
          <Link className="underline" href={`/${locale}/legal/privacy`}>
            {t.site.privacy}
          </Link>{" "}
          ·{" "}
          <Link className="underline" href={`/${locale}/legal/terms`}>
            {t.site.terms}
          </Link>{" "}
          ·{" "}
          <Link className="underline" href={`/${locale}/legal/community-rules`}>
            {t.site.communityRules}
          </Link>
        </nav>
        <p>{t.site.footerNote}</p>
      </div>
    </footer>
  );
}
