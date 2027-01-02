import Link from "next/link";

import { Logo } from "@/components/brand";
import { LanguageSwitch } from "@/components/language-switch";
import { getLocale, getMessages } from "@/i18n/messages";

/**
 * Shell for the only pages the website still serves: the legal pages and the
 * "use the phone app" notice. It links to nothing that proxy.ts closes.
 */
export default async function SiteLayout({
  children,
}: LayoutProps<"/[locale]">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <>
      <header className="on-primary hero-gradient relative text-on-primary">
        <a
          href="#main"
          className="sr-only focus:not-sr-only focus:absolute focus:start-2 focus:top-2 focus:rounded focus:bg-background focus:p-3 focus:text-primary"
        >
          {t.site.skipToContent}
        </a>
        <div className="mx-auto flex max-w-5xl flex-wrap items-center justify-between gap-2 px-4 py-3">
          <Link href={`/${locale}`} className="inline-flex min-h-12 items-center">
            <Logo />
          </Link>
          <LanguageSwitch
            locale={locale}
            label={t.nav.language}
            names={t.languages}
          />
        </div>
      </header>
      <main id="main" className="mx-auto w-full max-w-5xl flex-1 px-4 py-6">
        {children}
      </main>
    </>
  );
}
