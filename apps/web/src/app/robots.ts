import type { MetadataRoute } from "next";

import { siteUrl } from "@/lib/site";

/**
 * Pre-launch every page stays out of search engines. Setting
 * SEO_INDEXING=true (owner decision, at pilot) opens the public fish pages
 * and publishes the sitemap; private and shared-link pages stay closed.
 */
export default function robots(): MetadataRoute.Robots {
  if (process.env.SEO_INDEXING !== "true" || !siteUrl) {
    return { rules: { userAgent: "*", disallow: "/" } };
  }
  return {
    rules: {
      userAgent: "*",
      allow: ["/ml/species", "/en/species", "/hi/species", "/ar/species"],
      disallow: "/",
    },
    sitemap: `${siteUrl}/sitemap.xml`,
  };
}
