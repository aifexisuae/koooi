import type { Metadata } from "next";
import Link from "next/link";

import { locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { loadArticles } from "@/lib/articles";

export async function generateMetadata(): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getMessages();
  return {
    title: t.learnPage.title,
    description: t.learnPage.intro,
    alternates: {
      canonical: `/${locale}/learn`,
      languages: Object.fromEntries(locales.map((l) => [l, `/${l}/learn`])),
    },
  };
}

/** Published guides and articles (FR-16). */
export default async function LearnPage() {
  const locale = await getLocale();
  const t = await getMessages();
  const articles = await loadArticles(locale);
  const date = new Intl.DateTimeFormat(locale, { dateStyle: "medium" });
  return (
    <div className="flex flex-col gap-4">
      <header>
        <h1 className="text-3xl font-bold">{t.learnPage.title}</h1>
        <p className="mt-1 text-muted">{t.learnPage.intro}</p>
      </header>
      {articles.length === 0 && <p className="text-muted">{t.learnPage.empty}</p>}
      <ul className="grid gap-3 sm:grid-cols-2">
        {articles.map((a) => (
          <li key={a.slug}>
            <Link
              href={`/${locale}/learn/${a.slug}`}
              className="flex h-full flex-col gap-1 rounded-card border border-neutral-100 bg-surface p-4 hover:border-primary"
            >
              <span className="text-sm font-semibold text-primary">
                {(t.learnPage.topics as Record<string, string>)[a.topic] ?? a.topic}
              </span>
              <span lang={a.locale} className="text-lg font-bold">
                {a.title}
              </span>
              {a.summary && (
                <span lang={a.locale} className="text-muted">
                  {a.summary}
                </span>
              )}
              <time dateTime={a.publishedAt} className="mt-auto text-sm text-muted">
                {date.format(new Date(a.publishedAt))}
              </time>
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
