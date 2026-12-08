import { NextResponse, type NextRequest } from "next/server";

import { isLocale } from "@/i18n/config";
import ar from "@/i18n/messages/ar.json";
import en from "@/i18n/messages/en.json";
import hi from "@/i18n/messages/hi.json";
import ml from "@/i18n/messages/ml.json";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const DAY = /^\d{4}-\d{2}-\d{2}$/;
const HEADERS = { ml, en, hi, ar };

/** Quotes a CSV cell; a leading = + - @ is neutralised against formula injection. */
function cell(v: unknown): string {
  let s = v == null ? "" : String(v);
  if (/^[=+\-@\t\r]/.test(s)) s = `'${s}`;
  return `"${s.replace(/"/g, '""')}"`;
}

/** Redemptions of one shop as CSV (managers and owners; the RPC checks). */
export async function GET(request: NextRequest, ctx: RouteContext<"/api/merchant/[shop]/redemptions">) {
  if (!authEnabled) return new NextResponse(null, { status: 404 });
  const { shop } = await ctx.params;
  const q = request.nextUrl.searchParams;
  const from = q.get("from") ?? "";
  const to = q.get("to") ?? "";
  const l = q.get("locale") ?? "en";
  if (!UUID.test(shop) || !DAY.test(from) || !DAY.test(to)) return new NextResponse(null, { status: 400 });
  const h = HEADERS[isLocale(l) ? l : "en"].merchantPortal.csv;
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("shop_redemptions", { p_shop: shop, p_from: from, p_to: to });
  if (error) return new NextResponse(null, { status: error.code === "42501" ? 403 : 500 });
  const lines = [
    [h.date, h.offer, h.code, h.amount, h.staff].map(cell).join(","),
    ...(data ?? []).map((r) =>
      [r.redeemed_at, r.offer_title, r.code_hint, r.purchase_amount, r.staff_name].map(cell).join(","),
    ),
  ];
  return new NextResponse("﻿" + lines.join("\r\n") + "\r\n", {
    headers: {
      "content-type": "text/csv; charset=utf-8",
      "content-disposition": `attachment; filename="koooi-redemptions-${from}-${to}.csv"`,
      "cache-control": "no-store",
    },
  });
}
