import { redirect } from "next/navigation";

import { authEnabled } from "./config";
import { createClient } from "./supabase";

/** Roles that may open the admin app; each screen and RPC checks its own. */
export const staffRoles = ["admin", "moderator", "curator", "support", "finance"] as const;

export type Staff = { id: string; email: string | null; aal: string; roles: string[] };

/** Verified claims from the session token, or null. */
export async function getStaff(): Promise<Staff | null> {
  if (!authEnabled) return null;
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  const claims = data?.claims;
  if (!claims?.sub) return null;
  return {
    id: claims.sub,
    email: typeof claims.email === "string" ? claims.email : null,
    aal: typeof claims.aal === "string" ? claims.aal : "aal1",
    roles: Array.isArray(claims.app_roles)
      ? claims.app_roles.filter((r): r is string => typeof r === "string")
      : [],
  };
}

/**
 * Signed in, multi-factor (aal2) and holding a staff role, or redirected.
 * The database enforces the same rules on every admin call (D-21).
 */
export async function requireStaff(): Promise<Staff> {
  const staff = await getStaff();
  if (!staff) redirect("/sign-in");
  if (staff.aal !== "aal2") redirect("/mfa");
  if (!staff.roles.some((r) => (staffRoles as readonly string[]).includes(r))) {
    redirect("/sign-in?error=not_staff");
  }
  return staff;
}
