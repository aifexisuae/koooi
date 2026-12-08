/**
 * Admin sign-in is off unless ADMIN_AUTH_ENABLED is "true" and both public
 * Supabase values are set. Off, the app shows the static wireframe only.
 */
export const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
export const supabasePublishableKey = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ?? "";

export const authEnabled =
  process.env.ADMIN_AUTH_ENABLED === "true" &&
  supabaseUrl.length > 0 &&
  supabasePublishableKey.length > 0;
