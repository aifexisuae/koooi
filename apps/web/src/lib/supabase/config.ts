/**
 * Public Supabase settings. Sign-in stays off unless NEXT_PUBLIC_AUTH_ENABLED
 * is "true" and both public values are set, so a deployment without approved
 * auth settings (such as production today) shows no sign-in.
 */
export const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
export const supabasePublishableKey =
  process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ?? "";

export const authEnabled =
  process.env.NEXT_PUBLIC_AUTH_ENABLED === "true" &&
  supabaseUrl.length > 0 &&
  supabasePublishableKey.length > 0;
