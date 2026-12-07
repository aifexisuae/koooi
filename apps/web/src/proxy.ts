import { NextResponse, type NextRequest } from "next/server";

import { defaultLocale, isLocale, localeCookie } from "@/i18n/config";
import { refreshSession } from "@/lib/supabase/proxy";

/**
 * Sends locale-less paths to /<locale>/... . Uses the saved choice if any,
 * otherwise Malayalam (Malayalam-first, doc 04). Also keeps the sign-in
 * session fresh when sign-in is enabled.
 */
export async function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const first = pathname.split("/")[1];
  if (isLocale(first)) {
    const response = NextResponse.next({ request });
    if (request.cookies.get(localeCookie)?.value !== first) {
      response.cookies.set(localeCookie, first, {
        path: "/",
        maxAge: 60 * 60 * 24 * 365,
        sameSite: "lax",
      });
    }
    return refreshSession(request, response);
  }

  const saved = request.cookies.get(localeCookie)?.value;
  const locale = isLocale(saved) ? saved : defaultLocale;
  const url = request.nextUrl.clone();
  url.pathname = `/${locale}${pathname === "/" ? "" : pathname}`;
  return NextResponse.redirect(url);
}

export const config = {
  // Skip Next internals, API routes and files with an extension.
  matcher: ["/((?!_next|api|.*\\..*).*)"],
};
