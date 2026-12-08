import { createServerClient } from "@supabase/ssr";
import type { Database } from "@koooi/contracts";

import { supabasePublishableKey, supabaseUrl } from "./config";

/** True when the public Supabase settings exist (sign-in may still be off). */
export const publicDataAvailable =
  supabaseUrl.length > 0 && supabasePublishableKey.length > 0;

/**
 * Guest Supabase client with no session cookies, for public pages and
 * images. It can only call functions granted to anon.
 */
export function createPublicClient() {
  return createServerClient<Database>(supabaseUrl, supabasePublishableKey, {
    cookies: { getAll: () => [], setAll: () => {} },
  });
}
