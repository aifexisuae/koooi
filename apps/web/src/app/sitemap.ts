import type { MetadataRoute } from "next";

import { locales } from "@/i18n/config";
import { siteUrl } from "@/lib/site";
import { loadCatalogue } from "@/lib/species-catalogue";

/** Public fish pages in every language, with hreflang alternates. */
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
  return [entry("/species"), ...fish.map((s) => entry(`/species/${s.slug}`))];
}
