import { getCurrentUser } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";

/**
 * Unread notifications on the account link (S13-05). Signed-in members
 * only; nothing shows for guests, at zero or when sign-in is off.
 */
export async function UnreadBadge({ label }: { label: string }) {
  const user = await getCurrentUser();
  if (!user) return null;
  const supabase = await createClient();
  const { data } = await supabase.rpc("unread_notifications");
  const count = typeof data === "number" ? data : 0;
  if (count <= 0) return null;
  return (
    <span className="ms-1 inline-flex min-w-6 items-center justify-center rounded-full bg-accent px-1.5 text-sm font-bold text-on-accent">
      <span aria-hidden="true">{count > 99 ? "99+" : count}</span>
      <span className="sr-only">{label.replace("{count}", String(count))}</span>
    </span>
  );
}
