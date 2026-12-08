import type { Metadata } from "next";
import {
  Noto_Sans,
  Noto_Sans_Arabic,
  Noto_Sans_Devanagari,
  Noto_Sans_Malayalam,
} from "next/font/google";

import { dir, locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { defaultThemeId, themeIds, themeStorageKey } from "@/styles/themes";
import "../globals.css";

const latin = Noto_Sans({ subsets: ["latin"], variable: "--font-latin" });
const malayalam = Noto_Sans_Malayalam({
  subsets: ["malayalam"],
  variable: "--font-malayalam",
});
const devanagari = Noto_Sans_Devanagari({
  subsets: ["devanagari"],
  variable: "--font-devanagari",
});
const arabic = Noto_Sans_Arabic({
  subsets: ["arabic"],
  variable: "--font-arabic",
});

export function generateStaticParams() {
  return locales.map((locale) => ({ locale }));
}

export async function generateMetadata(): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getMessages();
  return {
    title: { default: t.meta.title, template: `%s · ${t.meta.title}` },
    description: t.meta.description,
    alternates: {
      canonical: `/${locale}`,
      languages: Object.fromEntries(locales.map((l) => [l, `/${l}`])),
    },
  };
}

// Applies the saved colour theme before first paint (no flash). Static
// string; the CSP allows inline scripts (next.config.ts).
const themeScript = `try{var t=localStorage.getItem(${JSON.stringify(
  themeStorageKey,
)});if(t&&t!==${JSON.stringify(defaultThemeId)}&&${JSON.stringify(
  themeIds,
)}.indexOf(t)>-1)document.documentElement.dataset.theme=t}catch(e){}`;

export default async function RootLayout({
  children,
}: LayoutProps<"/[locale]">) {
  const locale = await getLocale();
  return (
    <html
      lang={locale}
      dir={dir(locale)}
      suppressHydrationWarning
      className={`${latin.variable} ${malayalam.variable} ${devanagari.variable} ${arabic.variable} h-full antialiased`}
    >
      <head>
        <script dangerouslySetInnerHTML={{ __html: themeScript }} />
      </head>
      <body className="min-h-full flex flex-col">{children}</body>
    </html>
  );
}
