/** Public site origin without a trailing slash (NEXT_PUBLIC_SITE_URL). */
export const siteUrl = (process.env.NEXT_PUBLIC_SITE_URL ?? "").replace(
  /\/+$/,
  "",
);

/**
 * Public contact address shown on the legal pages (NEXT_PUBLIC_CONTACT_EMAIL).
 * Google Play needs it: people without the app must be able to ask for
 * their account to be deleted.
 */
export const contactEmail = process.env.NEXT_PUBLIC_CONTACT_EMAIL ?? "";
