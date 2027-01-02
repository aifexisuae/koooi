import { NextResponse, type NextRequest } from "next/server";

import { defaultLocale, isLocale, localeCookie } from "@/i18n/config";
import { isOpenPage } from "@/lib/open-pages";

/**
 * Closes the website to users: only the legal pages are served (see
 * lib/open-pages.ts). Every other page shows the "use the phone app" notice,
 * and API routes, files and form posts (server actions) get an empty 404.
 * Locale-less paths go to /<locale>/... with the saved choice, otherwise
 * Malayalam (Malayalam-first, doc 04).
 */
export function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const [, first, ...rest] = pathname.split("/");
  const reading = request.method === "GET" || request.method === "HEAD";
  if (!reading || first === "api" || pathname.includes(".")) {
    return new NextResponse(null, { status: 404 });
  }

  if (!isLocale(first)) {
    const saved = request.cookies.get(localeCookie)?.value;
    const locale = isLocale(saved) ? saved : defaultLocale;
    const url = request.nextUrl.clone();
    url.pathname = `/${locale}${pathname === "/" ? "" : pathname}`;
    return NextResponse.redirect(url);
  }

  let response: NextResponse;
  if (isOpenPage(rest.join("/"))) {
    response = NextResponse.next({ request });
  } else {
    const url = request.nextUrl.clone();
    url.pathname = `/${first}/closed`;
    url.search = "";
    response = NextResponse.rewrite(url);
  }
  if (request.cookies.get(localeCookie)?.value !== first) {
    response.cookies.set(localeCookie, first, {
      path: "/",
      maxAge: 60 * 60 * 24 * 365,
      sameSite: "lax",
    });
  }
  return response;
}

export const config = {
  // Only build output, the icon and robots.txt skip the proxy. Paths with a
  // dot must not, or they would reach closed pages.
  matcher: ["/((?!_next/static/|_next/image$|favicon\\.ico$|robots\\.txt$).*)"],
};
