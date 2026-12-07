import { createServerClient } from "@supabase/ssr";
import type { Database } from "@koooi/contracts";
import { io } from "next/cache";
import { cookies } from "next/headers";

import { supabasePublishableKey, supabaseUrl } from "./config";

/** Supabase client for Server Components, Server Actions and Route Handlers. */
export async function createClient() {
  const cookieStore = await cookies();
  // The auth client reads the clock to check token expiry; tell Cache
  // Components this is request-time work, not part of the static shell.
  await io();
  return createServerClient<Database>(supabaseUrl, supabasePublishableKey, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          for (const { name, value, options } of cookiesToSet) {
            // Skip unchanged cookies: setting a cookie in a Server Action makes
            // Next.js re-render the page, which would clear form input.
            if (cookieStore.get(name)?.value === value) continue;
            cookieStore.set(name, value, options);
          }
        } catch {
          // Server Components cannot set cookies; the proxy refreshes them.
        }
      },
    },
  });
}
