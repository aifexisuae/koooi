import { redirect } from "next/navigation";

import type { Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

export type CurrentUser = {
  id: string;
  email: string | null;
  roles: string[];
};

/** Verified user from the session token, or null. */
export async function getCurrentUser(): Promise<CurrentUser | null> {
  if (!authEnabled) return null;
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  const claims = data?.claims;
  if (!claims?.sub) return null;
  const roles = Array.isArray(claims.app_roles)
    ? claims.app_roles.filter((r): r is string => typeof r === "string")
    : [];
  return {
    id: claims.sub,
    email: typeof claims.email === "string" ? claims.email : null,
    roles,
  };
}

export async function requireUser(locale: Locale): Promise<CurrentUser> {
  const user = await getCurrentUser();
  if (!user) redirect(`/${locale}/sign-in`);
  return user;
}

/** Only same-site paths are allowed as post-sign-in destinations. */
export function safeNextPath(value: unknown, fallback: string): string {
  return typeof value === "string" &&
    value.startsWith("/") &&
    !value.startsWith("//") &&
    !value.includes("\\")
    ? value
    : fallback;
}
