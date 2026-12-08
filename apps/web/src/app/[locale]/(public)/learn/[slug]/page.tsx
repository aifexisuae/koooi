import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";

import { locales } from "@/i18n/config";
import { getLocale, getMessages } from "@/i18n/messages";
import { loadArticle } from "@/lib/articles";

// Articles are published at any time, so pages render on request.
export const instant = false;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/learn/[slug]">): Promise<Metadata> {
  const { slug } = await params;
  const locale = await getLocale();
  const a = await loadArticle(slug, locale);
  if (!a) return {};
  return {
    title: a.title,
    description: a.summary ?? a.paragraphs[0]?.slice(0, 160),
    alternates: {
      canonical: `/${a.locale}/learn/${a.slug}`,
      languages: Object.fromEntries(
        locales.filter((l) => a.languages.includes(l)).map((l) => [l, `/${l}/learn/${a.slug}`]),
      ),
    },
  };
}

/** One published article. Plain text only: paragraphs, no HTML. */
export default async function ArticlePage({ params }: PageProps<"/[locale]/learn/[slug]">) {
  const { slug } = await params;
  const locale = await getLocale();
  const t = await getMessages();
  const a = await loadArticle(slug, locale);
  if (!a) notFound();
  const date = new Intl.DateTimeFormat(locale, { dateStyle: "long" });
  return (
    <article lang={a.locale} className="mx-auto flex max-w-2xl flex-col gap-4">
      <Link href={`/${locale}/learn`} className="text-sm font-semibold text-primary">
        {t.learnPage.back}
      </Link>
      <header>
        <h1 className="text-3xl font-bold">{a.title}</h1>
        <time dateTime={a.publishedAt} className="text-sm text-muted">
          {date.format(new Date(a.publishedAt))}
        </time>
      </header>
      {a.locale !== locale && (
        <p role="note" className="rounded-lg bg-sun-200/40 p-3 text-sm">
          {t.learnPage.fallback}
        </p>
      )}
      {a.summary && <p className="text-lg text-muted">{a.summary}</p>}
      {a.paragraphs.map((p, i) => (
        <p key={i} className="whitespace-pre-line leading-relaxed">
          {p}
        </p>
      ))}
    </article>
  );
}
