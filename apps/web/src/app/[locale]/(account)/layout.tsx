import type { Metadata } from "next";

import { SiteFooter, SiteHeader } from "@/components/site-header";
import { getLocale, getMessages } from "@/i18n/messages";

/** Sign-in and account pages are never indexed. */
export const metadata: Metadata = { robots: { index: false, follow: false } };

/** Same shell as the public pages (header, footer) so account pages do not
 * look like a different site. Pages set their own width. */
export default async function AccountLayout({
  children,
}: LayoutProps<"/[locale]">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <>
      <SiteHeader locale={locale} t={t} />
      <main
        id="main"
        className="mx-auto flex w-full max-w-5xl flex-1 flex-col gap-6 px-4 py-6"
      >
        {children}
      </main>
      <SiteFooter locale={locale} t={t} />
    </>
  );
}
