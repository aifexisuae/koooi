import { NextResponse, type NextRequest } from "next/server";

import { defaultLocale, isLocale } from "@/i18n/config";
import { safeNextPath } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

/** OAuth (Google) return path: exchanges the code for a session cookie. */
export async function GET(request: NextRequest) {
  const { searchParams, origin } = request.nextUrl;
  const next = safeNextPath(searchParams.get("next"), "/");
  const code = searchParams.get("code");

  if (authEnabled && code) {
    const supabase = await createClient();
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (!error) return NextResponse.redirect(new URL(next, origin));
  }

  const first = next.split("/")[1];
  const locale = isLocale(first) ? first : defaultLocale;
  return NextResponse.redirect(
    new URL(`/${locale}/sign-in?error=oauth`, origin),
  );
}
