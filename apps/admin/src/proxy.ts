import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";

import { authEnabled, supabasePublishableKey, supabaseUrl } from "@/lib/config";

/** Keeps the session cookie fresh. Authorization is decided by pages and the database. */
export async function proxy(request: NextRequest) {
  const response = NextResponse.next({ request });
  if (!authEnabled) return response;
  const supabase = createServerClient(supabaseUrl, supabasePublishableKey, {
    cookies: {
      getAll() {
        return request.cookies.getAll();
      },
      setAll(cookiesToSet, headers) {
        for (const { name, value, options } of cookiesToSet) {
          request.cookies.set(name, value);
          response.cookies.set(name, value, options);
        }
        for (const [key, value] of Object.entries(headers ?? {})) {
          response.headers.set(key, value);
        }
      },
    },
  });
  await supabase.auth.getClaims();
  return response;
}

export const config = {
  matcher: ["/((?!_next|.*\\..*).*)"],
};
