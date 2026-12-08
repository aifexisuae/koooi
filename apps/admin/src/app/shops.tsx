import { createClient } from "@/lib/supabase";

import { decideShop } from "./actions";
import { button, colours, input } from "./ui";

/** Shops waiting for verification (FR-10). Admin only; every decision is audited. */
export async function ShopsSection() {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_shop_queue", { p_state: "pending" });
  if (error) return <p>The database refused the shop queue.</p>;
  const shops = data ?? [];
  return (
    <>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Check the evidence before verifying (for example GST or trade licence, ideally in person during the pilot).
        Verified shops can publish offers and redeem codes once the shops.offers flag is on.
      </p>
      {shops.length === 0 && <p>No shops waiting.</p>}
      <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
        {shops.map((s) => (
          <li key={s.id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
            <strong>{s.name}</strong>
            <div style={{ color: colours.muted, fontSize: 14 }}>
              {s.region_code} · {s.address} · {s.phone ?? "no phone"} · owner {s.owner_name ?? "private profile"} · applied{" "}
              {s.created_at.slice(0, 10)}
            </div>
            {s.evidence_note && <p style={{ whiteSpace: "pre-wrap" }}>Evidence: {s.evidence_note}</p>}
            <form action={decideShop} style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
              <input type="hidden" name="id" value={s.id} />
              <input
                name="reason"
                aria-label={`Reason for ${s.name}`}
                placeholder="Reason (shown to the shop if rejected; audit log)"
                required
                minLength={5}
                style={{ ...input, flex: 1, minWidth: 200 }}
              />
              <button type="submit" name="state" value="verified" style={button}>
                Verify
              </button>
              <button type="submit" name="state" value="rejected" style={{ ...button, background: colours.danger }}>
                Reject
              </button>
            </form>
          </li>
        ))}
      </ul>
    </>
  );
}
