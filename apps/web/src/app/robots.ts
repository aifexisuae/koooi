import type { MetadataRoute } from "next";

/** Nothing to index: the website only serves the legal pages (still drafts). */
export default function robots(): MetadataRoute.Robots {
  return { rules: { userAgent: "*", disallow: "/" } };
}
