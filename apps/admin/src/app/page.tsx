import type { CSSProperties, ReactNode } from "react";

/**
 * Admin app wireframe (doc 04 §7) with sample data. Static: nothing saves,
 * nothing connects to a database. Sign-in with mandatory MFA, roles and
 * audit come with the admin build (Phase 2/3). Not deployed.
 *
 * Staff-facing and English-only by owner decision (D-31 scope, 7 Dec 2026):
 * the four-language rule covers user-facing surfaces, not admin.
 */

const c = {
  primary: "#1A5CFF",
  surface: "#F3F7FF",
  line: "#C2CBDD",
  muted: "#3A4763",
  warning: "#8F5300",
  danger: "#C42B1C",
  blue100: "#DCE8FF",
};

const sections = [
  ["dashboard", "Dashboard"],
  ["verification", "Verification queues"],
  ["moderation", "Moderation"],
  ["curation", "Curation"],
  ["config", "Flags and config"],
  ["ai", "AI providers and budgets"],
  ["costs", "Costs"],
  ["audit", "Audit log"],
] as const;

const card: CSSProperties = {
  border: `1px solid ${c.line}`,
  borderRadius: 16,
  padding: 16,
  background: "#fff",
  scrollMarginTop: 16,
};
const row: CSSProperties = {
  display: "flex",
  flexWrap: "wrap",
  justifyContent: "space-between",
  gap: 8,
  padding: 12,
  borderRadius: 8,
  background: c.surface,
  marginBottom: 8,
};

function Section({
  id,
  title,
  children,
}: {
  id: string;
  title: string;
  children: ReactNode;
}) {
  return (
    <section id={id} aria-labelledby={`${id}-t`} style={card}>
      <h2 id={`${id}-t`} style={{ marginTop: 0, fontSize: 18 }}>
        {title}
      </h2>
      {children}
    </section>
  );
}

function Btn({ children, danger }: { children: ReactNode; danger?: boolean }) {
  return (
    <button
      type="button"
      disabled
      title="Not active in the wireframe"
      style={{
        minHeight: 40,
        padding: "0 12px",
        borderRadius: 8,
        border: `1px solid ${danger ? c.danger : c.line}`,
        color: danger ? c.danger : "inherit",
        background: "#fff",
        cursor: "not-allowed",
      }}
    >
      {children}
    </button>
  );
}

function Stat({ n, label }: { n: string; label: string }) {
  return (
    <div style={{ ...row, flexDirection: "column", textAlign: "center" }}>
      <strong style={{ fontSize: 24 }}>{n}</strong>
      <span style={{ color: c.muted, fontSize: 14 }}>{label}</span>
    </div>
  );
}

function Table({ head, rows }: { head: string[]; rows: string[][] }) {
  return (
    <div style={{ overflowX: "auto" }}>
      <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 14 }}>
        <thead>
          <tr>
            {head.map((h) => (
              <th
                key={h}
                style={{
                  textAlign: "start",
                  padding: 8,
                  borderBottom: `1px solid ${c.line}`,
                }}
              >
                {h}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((r) => (
            <tr key={r.join("|")}>
              {r.map((v, i) => (
                <td
                  key={i}
                  style={{ padding: 8, borderBottom: `1px solid ${c.surface}` }}
                >
                  {v}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default function AdminHome() {
  return (
    <div style={{ color: "#0F1B33" }}>
      <header
        style={{
          display: "flex",
          flexWrap: "wrap",
          alignItems: "center",
          gap: 12,
          padding: "12px 24px",
          background: c.surface,
          borderBottom: `1px solid ${c.line}`,
        }}
      >
        <strong style={{ color: c.primary, fontSize: 20 }}>Koooi Admin</strong>
        <span
          style={{
            border: `1px dashed ${c.muted}`,
            borderRadius: 4,
            padding: "0 6px",
            fontSize: 12,
          }}
        >
          Wireframe
        </span>
        <span style={{ marginInlineStart: "auto", fontSize: 14, color: c.muted }}>
          Signed in as admin (sample) · MFA verified
        </span>
      </header>
      <div
        style={{
          display: "grid",
          gridTemplateColumns: "minmax(10rem, 14rem) 1fr",
          gap: 24,
          padding: 24,
          maxWidth: 1200,
          margin: "0 auto",
        }}
      >
        <nav aria-label="Sections">
          <ul style={{ listStyle: "none", padding: 0, margin: 0, position: "sticky", top: 16 }}>
            {sections.map(([id, label]) => (
              <li key={id}>
                <a
                  href={`#${id}`}
                  style={{
                    display: "block",
                    padding: "12px 8px",
                    color: "inherit",
                    textDecoration: "none",
                  }}
                >
                  {label}
                </a>
              </li>
            ))}
          </ul>
        </nav>
        <main style={{ display: "flex", flexDirection: "column", gap: 24, minWidth: 0 }}>
          <p
            style={{
              margin: 0,
              padding: 12,
              border: `1px dashed ${c.line}`,
              borderRadius: 8,
              background: c.surface,
            }}
          >
            Wireframe with sample data. Nothing here saves or connects to a
            database. Destructive actions will need a reason and confirmation;
            role grants and refunds need step-up sign-in.
          </p>

          <Section id="dashboard" title="Dashboard">
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(9rem, 1fr))", gap: 8 }}>
              <Stat n="3" label="Shops to verify" />
              <Stat n="1" label="Clubs to verify" />
              <Stat n="5" label="Place corrections" />
              <Stat n="7" label="Reports open" />
              <Stat n="2" label="Appeals" />
              <Stat n="4" label="Support tickets" />
            </div>
          </Section>

          <Section id="verification" title="Verification queues">
            {[
              ["Malabar Rods (shop) · Kozhikode", "Submitted 2 days ago · GST and photo provided"],
              ["Kollam Lake Anglers (club) · Kollam", "Submitted today · 2 references"],
              ["Correction: Neyyar reservoir access", "“Permit desk moved to the east gate”"],
            ].map(([what, detail]) => (
              <div key={what} style={row}>
                <span>
                  <strong>{what}</strong>
                  <br />
                  <span style={{ color: c.muted, fontSize: 14 }}>{detail}</span>
                </span>
                <span style={{ display: "flex", gap: 8 }}>
                  <Btn>Approve</Btn>
                  <Btn danger>Reject with reason</Btn>
                </span>
              </div>
            ))}
          </Section>

          <Section id="moderation" title="Moderation">
            {[
              ["Post by Rahul M.", "Reported: unsafe fishing (2 reports)", "Due in 6 h"],
              ["Comment by user #4812", "Reported: abuse", "Due in 22 h"],
              ["Appeal from Sneha P.", "Post removed for selling", "Due in 40 h"],
            ].map(([what, why, due]) => (
              <div key={what} style={row}>
                <span>
                  <strong>{what}</strong> · {why}
                  <br />
                  <span style={{ color: c.warning, fontSize: 14 }}>{due}</span>
                </span>
                <span style={{ display: "flex", gap: 8 }}>
                  <Btn>Keep</Btn>
                  <Btn danger>Unpublish</Btn>
                </span>
              </div>
            ))}
          </Section>

          <Section id="curation" title="Curation">
            <Table
              head={["Species", "Malayalam", "Scientific", "Aliases", "Photos"]}
              rows={[
                ["Pearl spot", "കരിമീൻ", "Etroplus suratensis", "karimeen, green chromide", "3"],
                ["Asian seabass", "കാളാഞ്ചി", "Lates calcarifer", "kalanji, barramundi", "2"],
                ["Striped snakehead", "വരാൽ", "Channa striata", "varal, murrel", "0"],
              ]}
            />
            <p style={{ fontSize: 14, color: c.muted }}>
              Also: places on map, advisories (source link and expiry), blog CMS.
            </p>
          </Section>

          <Section id="config" title="Flags and config">
            <Table
              head={["Flag", "Scope", "State"]}
              rows={[
                ["community", "Kerala · all users", "On"],
                ["shops_offers", "Kerala · 10%", "On"],
                ["commerce", "All", "Off (needs legal approval)"],
                ["ai_fish_id", "Kerala · beta testers", "On"],
              ]}
            />
          </Section>

          <Section id="ai" title="AI providers and budgets">
            <Table
              head={["Order", "Provider", "Status", "Per-user daily cap"]}
              rows={[
                ["1", "Provider A (sample)", "Active", "5 IDs"],
                ["2", "Provider B (sample)", "Fallback", "5 IDs"],
              ]}
            />
            <div style={{ ...row, marginTop: 12 }}>
              <span>Monthly budget: ₹2,000 · used ₹640 (32%) · alerts at 50/80/100%</span>
              <Btn danger>Kill switch</Btn>
            </div>
          </Section>

          <Section id="costs" title="Costs (this month, sample)">
            <Table
              head={["Service", "Usage", "Cost"]}
              rows={[
                ["AI fish ID", "1,280 calls", "₹640"],
                ["Maps", "Free tier", "₹0"],
                ["Weather and tides", "Free tier", "₹0"],
                ["Email", "Free tier", "₹0"],
              ]}
            />
          </Section>

          <Section id="audit" title="Audit log">
            <Table
              head={["When", "Who", "Action", "Reason"]}
              rows={[
                ["Dec 7, 10:14", "admin", "Granted merchant_staff to user #3021", "Shop owner request"],
                ["Dec 7, 09:02", "moderator", "Unpublished post #881", "Selling fish"],
                ["Dec 6, 18:40", "admin", "Set flag shops_offers to 10%", "Pilot rollout"],
              ]}
            />
          </Section>
        </main>
      </div>
    </div>
  );
}
