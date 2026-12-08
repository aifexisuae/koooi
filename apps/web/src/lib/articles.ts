import { cacheLife } from "next/cache";

import type { Locale } from "@/i18n/config";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

export type ArticleSummary = {
  slug: string;
  topic: string;
  title: string;
  summary: string | null;
  /** Language the text is in (English when the reader's is missing). */
  locale: string;
  publishedAt: string;
};

export type Article = ArticleSummary & {
  /** Plain-text paragraphs; never rendered as HTML. */
  paragraphs: string[];
  languages: string[];
  updatedAt: string;
};

const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;

/** Published articles, cached for ten minutes per language. */
export async function loadArticles(locale: Locale): Promise<ArticleSummary[]> {
  "use cache";
  cacheLife("minutes");
  if (!publicDataAvailable) return [];
  const { data, error } = await createPublicClient().rpc("list_articles", {
    p_locale: locale,
  });
  if (error || !data) return [];
  return data.map((a) => ({
    slug: a.slug,
    topic: a.topic,
    title: a.title,
    summary: a.summary,
    locale: a.locale,
    publishedAt: a.published_at,
  }));
}

/** One published article, or null. */
export async function loadArticle(slug: string, locale: Locale): Promise<Article | null> {
  "use cache";
  cacheLife("minutes");
  if (!SLUG.test(slug) || !publicDataAvailable) return null;
  const { data, error } = await createPublicClient().rpc("get_article", {
    p_slug: slug,
    p_locale: locale,
  });
  const a = data?.[0];
  if (error || !a) return null;
  return {
    slug: a.slug,
    topic: a.topic,
    title: a.title,
    summary: a.summary,
    locale: a.locale,
    publishedAt: a.published_at,
    updatedAt: a.updated_at,
    languages: a.languages ?? [],
    paragraphs: a.body
      .split(/\n\s*\n/)
      .map((p) => p.trim())
      .filter(Boolean),
  };
}
