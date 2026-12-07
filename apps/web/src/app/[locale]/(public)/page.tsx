import Link from "next/link";

import { locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { authEnabled } from "@/lib/supabase/config";

export default async function Home() {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-6 p-8 text-center">
      <h1 className="text-4xl font-bold">{t.home.heading}</h1>
      <p className="text-lg">{t.home.tagline}</p>
      <p className="text-sm opacity-75">{t.home.comingSoon}</p>
      {authEnabled && (
        <Link
          href={`/${locale}/account`}
          className="inline-block min-h-12 rounded bg-[#0e5e6f] px-5 py-3 font-semibold text-white"
        >
          {t.home.account}
        </Link>
      )}
      <nav aria-label={t.nav.language}>
        <ul className="flex flex-wrap justify-center gap-3">
          {locales.map((l) => (
            <li key={l}>
              <Link
                href={`/${l}`}
                hrefLang={l}
                lang={l}
                aria-current={l === locale ? "page" : undefined}
                className="inline-block min-h-12 min-w-12 rounded px-3 py-3 underline-offset-4 hover:underline aria-[current=page]:font-bold"
              >
                {t.languages[l]}
              </Link>
            </li>
          ))}
        </ul>
      </nav>
    </main>
  );
}
