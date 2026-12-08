import { createClient } from "@/lib/supabase";

import { decideClub } from "./actions";
import { button, colours, input } from "./ui";

/** Clubs waiting for verification (FR-09). Admin only; every decision is audited. */
export async function ClubsSection() {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_club_queue", { p_state: "pending" });
  if (error) return <p>The database refused the club queue.</p>;
  const clubs = data ?? [];
  return (
    <>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Check the evidence before verifying (for example a society registration or a known organiser).
        Verified clubs can publish events once the clubs.events flag is on.
      </p>
      {clubs.length === 0 && <p>No clubs waiting.</p>}
      <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
        {clubs.map((s) => (
          <li key={s.id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
            <strong>{s.name}</strong>
            <div style={{ color: colours.muted, fontSize: 14 }}>
              {s.region_code} · {s.contact ?? "no contact"} · owner {s.owner_name ?? "private profile"} · applied{" "}
              {s.created_at.slice(0, 10)}
            </div>
            {s.evidence_note && <p style={{ whiteSpace: "pre-wrap" }}>Evidence: {s.evidence_note}</p>}
            <form action={decideClub} style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
              <input type="hidden" name="id" value={s.id} />
              <input
                name="reason"
                aria-label={`Reason for ${s.name}`}
                placeholder="Reason (shown to the club if rejected; audit log)"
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
