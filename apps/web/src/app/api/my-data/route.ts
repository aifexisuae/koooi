import { NextResponse } from "next/server";

import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

/** Download everything Koooi holds about the signed-in angler, as JSON. */
export async function GET() {
  if (!authEnabled) return new NextResponse(null, { status: 404 });
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  if (!claims?.claims?.sub) return new NextResponse(null, { status: 401 });
  const { data, error } = await supabase.rpc("export_my_data");
  if (error) return new NextResponse(null, { status: 500 });
  const day = new Date().toISOString().slice(0, 10);
  return new NextResponse(JSON.stringify(data, null, 2), {
    headers: {
      "content-type": "application/json; charset=utf-8",
      "content-disposition": `attachment; filename="koooi-my-data-${day}.json"`,
      "cache-control": "no-store",
    },
  });
}
