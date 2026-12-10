import { createClient } from "@/lib/supabase";

import { colours } from "./ui";

const rupees = (minor: number, currency: string) =>
  new Intl.NumberFormat("en-IN", { style: "currency", currency }).format(minor / 100);

/**
 * Shop orders overview (S10), read only. Anglers reserve online and pay the
 * shop at pickup, so no money passes through KOOOI and there is nothing to
 * reconcile. Admin with MFA; each read gives a reason for the audit trail.
 */
export async function OrdersSection() {
  const supabase = await createClient();
  const to = new Date();
  const from = new Date(to.getTime() - 29 * 86400000);
  const day = (d: Date) => d.toISOString().slice(0, 10);
  const [summary, latest] = await Promise.all([
    supabase.rpc("admin_order_summary", { p_from: day(from), p_to: day(to), p_reason: "orders overview" }),
    supabase.rpc("admin_orders", { p_state: null as unknown as string, p_shop: null as unknown as string, p_reason: "orders overview" }),
  ]);
  if (summary.error || latest.error) return <p>The database refused the orders overview.</p>;
  const rows = summary.data ?? [];
  const states = ["placed", "accepted", "ready", "collected", "declined", "cancelled", "expired"];
  const shops = [...new Map(rows.map((r) => [r.shop_id, r.shop_name])).entries()];
  const count = (shop: string, state: string) => rows.find((r) => r.shop_id === shop && r.state === state)?.orders ?? 0;
  const cell = { padding: "6px 8px", borderTop: `1px solid ${colours.line}`, textAlign: "right" as const };

  return (
    <>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Last 30 days. Anglers reserve online and pay the shop when they collect; no payments go through KOOOI.
        Ordering is visible to anglers only while the commerce.orders flag is on.
      </p>
      {shops.length === 0 ? (
        <p>No orders in the last 30 days.</p>
      ) : (
        <div style={{ overflowX: "auto" }}>
          <table style={{ borderCollapse: "collapse", width: "100%", fontSize: 14 }}>
            <thead>
              <tr>
                <th style={{ ...cell, textAlign: "left" }}>Shop</th>
                {states.map((s) => (
                  <th key={s} style={cell}>
                    {s}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {shops.map(([id, name]) => (
                <tr key={id}>
                  <td style={{ ...cell, textAlign: "left" }}>{name}</td>
                  {states.map((s) => (
                    <td key={s} style={cell}>
                      {count(id, s)}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      <h3 style={{ marginBottom: 4 }}>Latest orders</h3>
      <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 6 }}>
        {(latest.data ?? []).slice(0, 50).map((o) => (
          <li key={o.id} style={{ padding: 10, borderRadius: 8, background: colours.surface, fontSize: 14 }}>
            <strong>{o.ref}</strong> · {o.shop_name} · {o.state} · {rupees(o.total_minor, o.currency)} · placed{" "}
            {o.created_at.slice(0, 16).replace("T", " ")}
          </li>
        ))}
      </ul>
    </>
  );
}
