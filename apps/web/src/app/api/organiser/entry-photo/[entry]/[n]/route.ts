import { NextResponse } from "next/server";

import { authEnabled, supabasePublishableKey, supabaseUrl } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * Photo n of an event entry for the club's organisers (FR-09). The
 * entry-photo Edge Function checks the organiser and re-encodes the
 * original without metadata; this route only forwards the session.
 */
export async function GET(
  _req: Request,
  { params }: RouteContext<"/api/organiser/entry-photo/[entry]/[n]">,
) {
  if (!authEnabled) return new NextResponse(null, { status: 404 });
  const { entry, n } = await params;
  const index = Number(n);
  if (!UUID.test(entry) || !Number.isInteger(index) || index < 0 || index > 5)
    return new NextResponse(null, { status: 400 });
  const supabase = await createClient();
  const { data } = await supabase.auth.getSession();
  const token = data.session?.access_token;
  if (!token) return new NextResponse(null, { status: 401 });
  const res = await fetch(`${supabaseUrl}/functions/v1/entry-photo`, {
    method: "POST",
    headers: {
      authorization: `Bearer ${token}`,
      apikey: supabasePublishableKey,
      "content-type": "application/json",
    },
    body: JSON.stringify({ entry_id: entry, n: index }),
    cache: "no-store",
  }).catch(() => null);
  if (!res?.ok || res.headers.get("content-type") !== "image/jpeg")
    return new NextResponse(null, { status: res?.status === 403 ? 403 : 404 });
  return new NextResponse(res.body, {
    headers: {
      "content-type": "image/jpeg",
      "cache-control": "private, max-age=300",
      "x-content-type-options": "nosniff",
    },
  });
}
