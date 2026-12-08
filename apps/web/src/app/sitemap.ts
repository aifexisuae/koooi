import type { MetadataRoute } from "next";

import { locales } from "@/i18n/config";
import { siteUrl } from "@/lib/site";
import { loadArticles } from "@/lib/articles";
import { loadCatalogue } from "@/lib/species-catalogue";

/** Public fish pages and articles in every language, with hreflang alternates. */
export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  if (!siteUrl) return [];
  const fish = await loadCatalogue("en");
  const entry = (path: string): MetadataRoute.Sitemap[number] => ({
    url: `${siteUrl}/en${path}`,
    alternates: {
      languages: Object.fromEntries(
        locales.map((l) => [l, `${siteUrl}/${l}${path}`]),
      ),
    },
  });
  const articles = await loadArticles("en");
  return [
    entry("/species"),
    ...fish.map((s) => entry(`/species/${s.slug}`)),
    entry("/learn"),
    ...articles.map((a) => entry(`/learn/${a.slug}`)),
  ];
}
