import { SiteFooter, SiteHeader } from "@/components/site-header";
import { getLocale, getMessages } from "@/i18n/messages";

/** Customer web shell: header with language switch, main, footer. */
export default async function PublicLayout({
  children,
}: LayoutProps<"/[locale]">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <>
      <SiteHeader locale={locale} t={t} />
      <main id="main" className="mx-auto w-full max-w-5xl flex-1 px-4 py-6">
        {children}
      </main>
      <SiteFooter locale={locale} t={t} />
    </>
  );
}
