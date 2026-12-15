import Link from "next/link";
import { Suspense, type ReactNode } from "react";

import { authEnabled } from "@/lib/config";
import { requireStaff } from "@/lib/staff";
import { createClient } from "@/lib/supabase";

import { ArticlesSection } from "./articles";
import { RegulationsSection } from "./regulations";
import { OrdersSection } from "./orders";
import { ShopsSection } from "./shops";
import { ClubsSection } from "./clubs";
import { SupportSection } from "./support";
import {
  decideAppeal,
  moderate,
  postAdvisory,
  resolveSuggestion,
  setFlag,
  setSpeciesState,
  signOut,
  withdrawAdvisory,
} from "./actions";
import { Alert, button, colours, input } from "./ui";
import { Wireframe } from "./wireframe";

/**
 * Admin dashboard (doc 04 §7). With sign-in off it shows the static
 * wireframe. With sign-in on, every screen needs a staff role and an MFA
 * session; each database call checks role, aal2 and a reason again.
 */
export default function AdminHome({ searchParams }: PageProps<"/">) {
  if (!authEnabled) return <Wireframe />;
  return (
    <Suspense fallback={<p style={{ padding: 24 }}>Loading…</p>}>
      <Dashboard searchParams={searchParams} />
    </Suspense>
  );
}

const card = {
  border: `1px solid ${colours.line}`,
  borderRadius: 16,
  padding: 16,
  background: "#fff",
} as const;

function Section({ id, title, children }: { id: string; title: string; children: ReactNode }) {
  return (
    <section id={id} aria-labelledby={`${id}-t`} style={card}>
      <h2 id={`${id}-t`} style={{ marginTop: 0, fontSize: 18 }}>
        {title}
      </h2>
      {children}
    </section>
  );
}

const th = { textAlign: "start", padding: 8, borderBottom: `1px solid ${colours.line}` } as const;
const td = { padding: 8, borderBottom: `1px solid ${colours.surface}`, verticalAlign: "top" } as const;
const money = (minor: number | null) => (minor == null ? "–" : `₹${(minor / 100).toFixed(2)}`);

async function Dashboard({ searchParams }: { searchParams: PageProps<"/">["searchParams"] }) {
  const staff = await requireStaff();
  const isAdmin = staff.roles.includes("admin");
  const canCurate = isAdmin || staff.roles.includes("curator");
  const canModerate = isAdmin || staff.roles.includes("moderator");
  const canSupport = isAdmin || staff.roles.includes("support");
  const supabase = await createClient();
  const [flags, usage, audit, queue, suggestions, catalogue, advisories, regions, reports, appeals, articles, regulations] =
    await Promise.all([
    isAdmin ? supabase.rpc("admin_list_flags", {}) : null,
    isAdmin ? supabase.rpc("ai_provider_usage", {}) : null,
    isAdmin ? supabase.rpc("admin_audit_log", { p_limit: 25 }) : null,
    canCurate ? supabase.rpc("admin_species_queue", {}) : null,
    canCurate ? supabase.rpc("admin_species_suggestions", {}) : null,
    canCurate ? supabase.rpc("list_species", { p_locale: "en" }) : null,
    canCurate ? supabase.rpc("admin_list_advisories", {}) : null,
    canCurate ? supabase.rpc("list_regions", { p_locale: "en" }) : null,
    canModerate ? supabase.rpc("admin_moderation_queue", {}) : null,
    canModerate ? supabase.rpc("admin_appeal_queue", {}) : null,
    canCurate ? supabase.rpc("admin_list_articles", {}) : null,
    canCurate ? supabase.rpc("admin_list_regulations", {}) : null,
  ]);
  const { saved, error } = await searchParams;

  return (
    <div style={{ color: colours.ink }}>
      <header
        style={{
          display: "flex",
          flexWrap: "wrap",
          alignItems: "center",
          gap: 12,
          padding: "12px 24px",
          background: colours.surface,
          borderBottom: `1px solid ${colours.line}`,
        }}
      >
        <strong style={{ fontSize: 20 }}>Koooi Admin</strong>
        <span style={{ color: colours.muted }}>
          {staff.email} · {staff.roles.join(", ")} · MFA on
        </span>
        <form action={signOut} style={{ marginInlineStart: "auto" }}>
          <button type="submit" style={{ ...button, background: "transparent", color: "inherit", border: "1px solid" }}>
            Sign out
          </button>
        </form>
      </header>
      <main style={{ display: "flex", flexDirection: "column", gap: 16, padding: 24, maxWidth: 1100 }}>
        {saved && <p role="status">Saved and recorded in the audit log.</p>}
        {error === "reason" && <Alert>Give a reason of at least 5 characters.</Alert>}
        {error === "denied" && <Alert>The database refused that change.</Alert>}
        {error === "english" && <Alert>A notice needs at least an English title.</Alert>}
        {error === "article" && <Alert>An article needs at least an English title and body.</Alert>}

        {flags && (
          <Section id="flags" title="Flags (kill switches)">
            <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 14 }}>
              <thead>
                <tr>
                  <th style={th}>Flag</th>
                  <th style={th}>State</th>
                  <th style={th}>Change (reason required)</th>
                </tr>
              </thead>
              <tbody>
                {(flags.data ?? []).map((f) => (
                  <tr key={f.key}>
                    <td style={td}>
                      <code>{f.key}</code>
                      <div style={{ color: colours.muted }}>{f.description}</div>
                    </td>
                    <td style={td}>{f.enabled ? "On" : "Off"}</td>
                    <td style={td}>
                      <form action={setFlag} style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                        <input type="hidden" name="key" value={f.key} />
                        <input type="hidden" name="enabled" value={f.enabled ? "false" : "true"} />
                        <input
                          name="reason"
                          aria-label={`Reason for changing ${f.key}`}
                          placeholder="Reason"
                          required
                          minLength={5}
                          style={{ ...input, flex: 1, minWidth: 160 }}
                        />
                        <button type="submit" style={f.enabled ? { ...button, background: colours.danger } : button}>
                          {f.enabled ? "Turn off" : "Turn on"}
                        </button>
                      </form>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </Section>
        )}

        {usage && (
          <Section id="ai" title="AI providers and budgets">
            <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 14 }}>
              <thead>
                <tr>
                  {["Provider", "On", "Calls today", "Spent today", "Day limit", "Spent this month", "Month limit"].map((h) => (
                    <th key={h} style={th}>
                      {h}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {(usage.data ?? []).map((p) => (
                  <tr key={p.key}>
                    <td style={td}>{p.display_name}</td>
                    <td style={td}>{p.enabled ? "Yes" : "No"}</td>
                    <td style={td}>{p.calls_today}</td>
                    <td style={td}>{money(p.spent_today_minor)}</td>
                    <td style={td}>{money(p.day_limit_minor)}</td>
                    <td style={td}>{money(p.spent_month_minor)}</td>
                    <td style={td}>{money(p.month_limit_minor)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </Section>
        )}

        {queue && (
          <Section id="species" title="Species waiting for review">
            {(queue.data ?? []).length === 0 && <p>Nothing waiting.</p>}
            <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
              {(queue.data ?? []).map((s) => (
                <li key={s.slug} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
                  <strong>{s.common_name ?? s.slug}</strong> <i>{s.scientific_name}</i>{" "}
                  <Link href={`/species/${s.slug}`}>Edit names</Link>
                  <div style={{ color: colours.muted, fontSize: 14 }}>
                    {s.malayalam_name} · {s.habitat} · {s.review_state} · source: {s.source}
                  </div>
                  <form action={setSpeciesState} style={{ display: "flex", flexWrap: "wrap", gap: 8, marginTop: 8 }}>
                    <input type="hidden" name="slug" value={s.slug} />
                    <input
                      name="reason"
                      aria-label={`Reason for ${s.slug}`}
                      placeholder="Reason"
                      required
                      minLength={5}
                      style={{ ...input, flex: 1, minWidth: 160 }}
                    />
                    <button type="submit" name="state" value="approved" style={button}>
                      Approve
                    </button>
                    <button type="submit" name="state" value="retired" style={{ ...button, background: colours.danger }}>
                      Retire
                    </button>
                  </form>
                </li>
              ))}
            </ul>
          </Section>
        )}

        {isAdmin && (
          <Section id="shops" title="Shop verification">
            <ShopsSection />
          </Section>
        )}

        {isAdmin && (
          <Section id="orders" title="Shop orders">
            <OrdersSection />
          </Section>
        )}

        {isAdmin && (
          <Section id="clubs" title="Club verification">
            <ClubsSection />
          </Section>
        )}

        {canSupport && (
          <Section id="support" title="Support tickets">
            <SupportSection />
          </Section>
        )}

        {reports && (
          <Section id="moderation" title="Moderation queue">
            <p style={{ color: colours.muted, marginTop: 0 }}>
              Reported posts and comments. Three open reports hide an item until you decide. Reporters stay anonymous.
            </p>
            {(reports.data ?? []).length === 0 && <p>Nothing to review.</p>}
            <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
              {(reports.data ?? []).map((r) => (
                <li key={r.target_id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
                  <div style={{ color: colours.muted, fontSize: 14 }}>
                    {r.target_kind} · {r.district_name} · {r.author_name ?? "private profile"} · {r.moderation_state} ·{" "}
                    {r.open_reports} open report{r.open_reports === 1 ? "" : "s"}
                    {(r.reasons ?? []).length > 0 && ` (${(r.reasons ?? []).join(", ")})`}
                  </div>
                  <p style={{ margin: "8px 0", whiteSpace: "pre-wrap" }}>{r.body || "(photo only)"}</p>
                  <form action={moderate} style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                    <input type="hidden" name="kind" value={r.target_kind} />
                    <input type="hidden" name="id" value={r.target_id} />
                    <input
                      name="reason"
                      aria-label={`Reason for ${r.target_kind} ${r.target_id}`}
                      placeholder="Reason (shown to the author)"
                      required
                      minLength={5}
                      style={{ ...input, flex: 1, minWidth: 200 }}
                    />
                    <button type="submit" name="decision" value="remove" style={{ ...button, background: colours.danger }}>
                      Remove
                    </button>
                    <button type="submit" name="decision" value="restore" style={button}>
                      Keep
                    </button>
                  </form>
                </li>
              ))}
            </ul>
          </Section>
        )}

        {appeals && (
          <Section id="appeals" title="Appeals">
            <p style={{ color: colours.muted, marginTop: 0 }}>
              Authors can appeal a removal once. A different moderator from the one who removed it decides.
            </p>
            {(appeals.data ?? []).length === 0 && <p>No open appeals.</p>}
            <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
              {(appeals.data ?? []).map((a) => (
                <li key={a.appeal_id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
                  <div style={{ color: colours.muted, fontSize: 14 }}>
                    {a.target_kind} · removed for: {a.removal_reason}
                  </div>
                  <p style={{ margin: "8px 0", whiteSpace: "pre-wrap" }}>{a.excerpt}</p>
                  <p style={{ margin: "8px 0" }}>
                    <strong>Appeal:</strong> {a.appeal_body}
                  </p>
                  {a.can_decide ? (
                    <form action={decideAppeal} style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                      <input type="hidden" name="id" value={a.appeal_id} />
                      <input
                        name="reason"
                        aria-label={`Reason for appeal ${a.appeal_id}`}
                        placeholder="Reason (shown to the author)"
                        required
                        minLength={5}
                        style={{ ...input, flex: 1, minWidth: 200 }}
                      />
                      <button type="submit" name="decision" value="overturn" style={button}>
                        Restore
                      </button>
                      <button
                        type="submit"
                        name="decision"
                        value="uphold"
                        style={{ ...button, background: colours.danger }}
                      >
                        Keep removed
                      </button>
                    </form>
                  ) : (
                    <p style={{ color: colours.muted, margin: 0 }}>You removed this item, so another moderator decides.</p>
                  )}
                </li>
              ))}
            </ul>
          </Section>
        )}

        {articles && (
          <Section id="articles" title="Articles (Learn)">
            <ArticlesSection rows={articles.data ?? []} />
          </Section>
        )}

        {regulations && (
          <Section id="regulations" title="Fishing regulations">
            <RegulationsSection
              rows={regulations.data ?? []}
              regions={regions?.data ?? []}
              species={catalogue?.data ?? []}
            />
          </Section>
        )}

        {advisories && (
          <Section id="advisories" title="Safety notices (districts)">
            <p style={{ color: colours.muted, marginTop: 0 }}>
              Shown on the Today screen to everyone in the district (state notices show in every district). English is
              required; other languages fall back to English.
            </p>
            {(advisories.data ?? []).length === 0 && <p>No live notices.</p>}
            <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
              {(advisories.data ?? []).map((a) => (
                <li key={a.id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
                  <strong>{a.title}</strong>
                  <div style={{ color: colours.muted, fontSize: 14 }}>
                    {a.region_code} · {a.severity} · until {a.ends_at.slice(0, 16).replace("T", " ")} UTC ·{" "}
                    {(a.languages ?? []).join(", ")}
                  </div>
                  <form action={withdrawAdvisory} style={{ display: "flex", flexWrap: "wrap", gap: 8, marginTop: 8 }}>
                    <input type="hidden" name="id" value={a.id} />
                    <input
                      name="reason"
                      aria-label={`Reason to withdraw ${a.title}`}
                      placeholder="Reason"
                      required
                      minLength={5}
                      style={{ ...input, flex: 1, minWidth: 160 }}
                    />
                    <button type="submit" style={{ ...button, background: colours.danger }}>
                      Withdraw
                    </button>
                  </form>
                </li>
              ))}
            </ul>
            <form action={postAdvisory} style={{ display: "grid", gap: 8, marginTop: 16 }}>
              <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                <select name="region" aria-label="Region" required defaultValue="" style={input}>
                  <option value="" disabled>
                    Region
                  </option>
                  {(regions?.data ?? [])
                    .filter((r) => r.level !== "country")
                    .map((r) => (
                      <option key={r.code} value={r.code}>
                        {r.name} ({r.level})
                      </option>
                    ))}
                </select>
                <select name="severity" aria-label="Severity" defaultValue="caution" style={input}>
                  <option value="info">Info</option>
                  <option value="caution">Caution</option>
                  <option value="danger">Danger</option>
                </select>
                <select name="hours" aria-label="Lasts for" defaultValue="24" style={input}>
                  <option value="6">6 hours</option>
                  <option value="24">1 day</option>
                  <option value="72">3 days</option>
                  <option value="168">1 week</option>
                  <option value="744">31 days</option>
                </select>
              </div>
              {(
                [
                  ["en", "English (required)", "ltr"],
                  ["ml", "Malayalam", "ltr"],
                  ["hi", "Hindi", "ltr"],
                  ["ar", "Arabic", "rtl"],
                ] as const
              ).map(([l, label, dir]) => (
                <fieldset key={l} style={{ border: `1px solid ${colours.line}`, borderRadius: 8, padding: 8 }}>
                  <legend>{label}</legend>
                  <input
                    name={`title_${l}`}
                    aria-label={`${label} title`}
                    placeholder="Title"
                    lang={l}
                    dir={dir}
                    required={l === "en"}
                    maxLength={120}
                    style={{ ...input, width: "100%", boxSizing: "border-box" }}
                  />
                  <textarea
                    name={`body_${l}`}
                    aria-label={`${label} details`}
                    placeholder="Details (optional)"
                    lang={l}
                    dir={dir}
                    maxLength={1000}
                    rows={2}
                    style={{ ...input, width: "100%", boxSizing: "border-box", marginTop: 8 }}
                  />
                </fieldset>
              ))}
              <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
                <input
                  name="reason"
                  aria-label="Reason for posting"
                  placeholder="Reason (for example: IMD rough sea warning)"
                  required
                  minLength={5}
                  style={{ ...input, flex: 1, minWidth: 200 }}
                />
                <button type="submit" style={button}>
                  Post notice
                </button>
              </div>
            </form>
          </Section>
        )}

        {suggestions && (
          <Section id="suggestions" title="Fish suggested by anglers">
            <p style={{ color: colours.muted, marginTop: 0 }}>
              Text only: the angler and any location stay private. Link an existing species when accepting a local name.
            </p>
            {(suggestions.data ?? []).length === 0 && <p>No open suggestions.</p>}
            <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
              {(suggestions.data ?? []).map((g) => (
                <li key={g.id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
                  <strong lang={g.locale}>{g.proposed_name}</strong> {g.scientific && <i>{g.scientific}</i>}
                  <div style={{ color: colours.muted, fontSize: 14 }}>
                    {g.locale} · {g.created_at.slice(0, 10)}
                    {g.note && <> · {g.note}</>}
                  </div>
                  <form action={resolveSuggestion} style={{ display: "flex", flexWrap: "wrap", gap: 8, marginTop: 8 }}>
                    <input type="hidden" name="id" value={g.id} />
                    <select name="species" aria-label="Link to species" defaultValue="" style={input}>
                      <option value="">No catalogue link</option>
                      {(catalogue?.data ?? []).map((c) => (
                        <option key={c.slug} value={c.slug}>
                          {c.common_name} ({c.scientific_name})
                        </option>
                      ))}
                    </select>
                    <input
                      name="reason"
                      aria-label={`Reason for ${g.proposed_name}`}
                      placeholder="Reason"
                      required
                      minLength={5}
                      style={{ ...input, flex: 1, minWidth: 160 }}
                    />
                    <button type="submit" name="state" value="accepted" style={button}>
                      Accept
                    </button>
                    <button type="submit" name="state" value="rejected" style={{ ...button, background: colours.danger }}>
                      Reject
                    </button>
                  </form>
                </li>
              ))}
            </ul>
          </Section>
        )}

        {audit && (
          <Section id="audit" title="Audit log (latest 25)">
            <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 14 }}>
              <thead>
                <tr>
                  {["When (UTC)", "Who", "Action", "What", "Reason"].map((h) => (
                    <th key={h} style={th}>
                      {h}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {(audit.data ?? []).map((a) => (
                  <tr key={a.id}>
                    <td style={td}>{a.occurred_at.slice(0, 16).replace("T", " ")}</td>
                    <td style={td}>
                      {a.actor_email ?? "system"} ({a.actor_aal ?? "–"})
                    </td>
                    <td style={td}>{a.action}</td>
                    <td style={td}>
                      {a.entity_type} {a.entity_id}
                    </td>
                    <td style={td}>{a.reason}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </Section>
        )}
      </main>
    </div>
  );
}
