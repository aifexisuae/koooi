/** Public site origin without a trailing slash (NEXT_PUBLIC_SITE_URL). */
export const siteUrl = (process.env.NEXT_PUBLIC_SITE_URL ?? "").replace(
  /\/+$/,
  "",
);
