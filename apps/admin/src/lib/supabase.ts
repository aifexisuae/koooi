import { createServerClient } from "@supabase/ssr";
import type { Database } from "@koooi/contracts";
import { io } from "next/cache";
import { cookies } from "next/headers";

import { supabasePublishableKey, supabaseUrl } from "./config";

/** Supabase client for Server Components and Server Actions (publishable key only). */
export async function createClient() {
  const cookieStore = await cookies();
  await io();
  return createServerClient<Database>(supabaseUrl, supabasePublishableKey, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          for (const { name, value, options } of cookiesToSet) {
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
