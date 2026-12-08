import { createClient } from "@/lib/supabase";

import { answerTicket } from "./actions";
import { button, colours, input } from "./ui";

/** Open support tickets with their threads and an answer form. */
export async function SupportSection() {
  const supabase = await createClient();
  const { data: queue, error } = await supabase.rpc("admin_ticket_queue", { p_state: "open" });
  if (error) return <p>The database refused the support queue.</p>;
  const tickets = (queue ?? []).slice(0, 20);
  const threads = await Promise.all(
    tickets.map((t) => supabase.rpc("admin_ticket_messages", { p_ticket_id: t.id }).then((r) => r.data ?? [])),
  );
  return (
    <>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Oldest first. Members see answers as from Koooi support, never your name. Never ask for passwords or exact
        spots.
      </p>
      {tickets.length === 0 && <p>No open tickets.</p>}
      <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
        {tickets.map((t, i) => (
          <li key={t.id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
            <strong>{t.subject}</strong>
            <div style={{ color: colours.muted, fontSize: 14 }}>
              {t.category} · {t.member_name ?? "private profile"} · opened {t.created_at.slice(0, 16).replace("T", " ")}{" "}
              UTC
            </div>
            <ol style={{ paddingInlineStart: 18 }}>
              {threads[i].map((m) => (
                <li key={m.id} style={{ margin: "6px 0", whiteSpace: "pre-wrap" }}>
                  <em>{m.from_staff ? "Support" : "Member"}:</em> {m.body}
                </li>
              ))}
            </ol>
            <form action={answerTicket} style={{ display: "grid", gap: 8 }}>
              <input type="hidden" name="id" value={t.id} />
              <textarea
                name="body"
                aria-label={`Answer to ${t.subject}`}
                placeholder="Answer"
                rows={3}
                maxLength={4000}
                style={input}
              />
              <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                <input
                  name="reason"
                  aria-label={`Reason for ticket ${t.id}`}
                  placeholder="Reason (audit log)"
                  required
                  minLength={5}
                  style={{ ...input, flex: 1, minWidth: 160 }}
                />
                <button type="submit" style={button}>
                  Send answer
                </button>
                <button type="submit" name="close" value="1" style={{ ...button, background: colours.muted }}>
                  Close
                </button>
              </div>
            </form>
          </li>
        ))}
      </ul>
    </>
  );
}
