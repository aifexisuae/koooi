import type { MetadataRoute } from "next";

/** Pre-launch: keep every page out of search engines. Revisit at pilot. */
export default function robots(): MetadataRoute.Robots {
  return { rules: { userAgent: "*", disallow: "/" } };
}
