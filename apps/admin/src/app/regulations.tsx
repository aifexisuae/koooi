import type { Database } from "@koooi/contracts";

import { deleteRegulation, saveRegulation } from "./actions";
import { button, colours, input } from "./ui";

type Fn = Database["public"]["Functions"];
type Row = Fn["admin_list_regulations"]["Returns"][number];
type Region = Fn["list_regions"]["Returns"][number];
type Species = Fn["list_species"]["Returns"][number];

const LOCALES = [
  ["en", "English (required)"],
  ["ml", "Malayalam"],
  ["hi", "Hindi"],
  ["ar", "Arabic"],
] as const;
export const REGULATION_CATEGORIES = [
  "season",
  "bag_limit",
  "size_limit",
  "gear_restriction",
  "licence",
  "general",
] as const;

/**
 * Fishing regulations (S14-03): create, edit and delete rules for a region,
 * optionally for one species, with title and markdown body in each language.
 * Shown in the apps only while the regulations.public flag is on.
 */
export function RegulationsSection({ rows, regions, species }: { rows: Row[]; regions: Region[]; species: Species[] }) {
  return (
    <>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Shown to everyone in the region (state rules show in every district) while the <code>regulations.public</code>{" "}
        flag is on. Body is markdown: paragraphs, <code>**bold**</code>, <code>_italic_</code> and <code>- lists</code>.
        Untick &quot;Placeholder&quot; only once a rule is checked against the official source.
      </p>
      {rows.length === 0 && <p>No rules yet.</p>}
      <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
        {rows.map((r) => (
          <li key={r.id} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
            <strong>{r.title_en}</strong>
            <div style={{ color: colours.muted, fontSize: 14 }}>
              {r.region_code} · {r.category}
              {r.species_slug && ` · ${r.species_slug}`} · from {r.effective_from}
              {r.effective_until && ` until ${r.effective_until}`}
              {r.indicative && " · placeholder"}
            </div>
            <details style={{ marginTop: 8 }}>
              <summary>Edit</summary>
              <RegulationForm row={r} regions={regions} species={species} />
              <form action={deleteRegulation} style={{ display: "flex", flexWrap: "wrap", gap: 8, marginTop: 8 }}>
                <input type="hidden" name="id" value={r.id} />
                <input
                  name="reason"
                  aria-label={`Reason for deleting ${r.title_en}`}
                  placeholder="Reason for deleting"
                  required
                  minLength={5}
                  style={{ ...input, flex: 1, minWidth: 160 }}
                />
                <button type="submit" style={{ ...button, background: colours.danger }}>
                  Delete
                </button>
              </form>
            </details>
          </li>
        ))}
      </ul>
      <h3 style={{ marginBottom: 4 }}>New rule</h3>
      <RegulationForm regions={regions} species={species} />
    </>
  );
}

function RegulationForm({ row, regions, species }: { row?: Row; regions: Region[]; species: Species[] }) {
  const text = (kind: "title" | "body", l: string) =>
    row ? ((row as Record<string, unknown>)[`${kind}_${l}`] as string | null) ?? "" : "";
  return (
    <form action={saveRegulation} style={{ display: "grid", gap: 8, marginTop: 8 }}>
      {row && <input type="hidden" name="id" value={row.id} />}
      <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
        <select name="region" aria-label="Region" defaultValue={row?.region_code ?? "IN-KL"} style={input}>
          {regions.map((r) => (
            <option key={r.code} value={r.code}>
              {r.name} ({r.code})
            </option>
          ))}
        </select>
        <select name="category" aria-label="Category" defaultValue={row?.category ?? "general"} style={input}>
          {REGULATION_CATEGORIES.map((c) => (
            <option key={c} value={c}>
              {c}
            </option>
          ))}
        </select>
        <select name="species" aria-label="Species" defaultValue={row?.species_slug ?? ""} style={input}>
          <option value="">All species</option>
          {species.map((s) => (
            <option key={s.slug} value={s.slug}>
              {s.common_name}
            </option>
          ))}
        </select>
        <label style={{ display: "flex", alignItems: "center", gap: 6 }}>
          From
          <input type="date" name="from" required defaultValue={row?.effective_from ?? ""} style={input} />
        </label>
        <label style={{ display: "flex", alignItems: "center", gap: 6 }}>
          Until
          <input type="date" name="until" defaultValue={row?.effective_until ?? ""} style={input} />
        </label>
        <label style={{ display: "flex", alignItems: "center", gap: 6 }}>
          <input type="checkbox" name="indicative" value="1" defaultChecked={row?.indicative ?? true} />
          Placeholder (not yet checked)
        </label>
      </div>
      {LOCALES.map(([l, label]) => (
        <fieldset key={l} style={{ border: `1px solid ${colours.line}`, borderRadius: 8, display: "grid", gap: 6 }}>
          <legend>{label}</legend>
          <input
            name={`title_${l}`}
            aria-label={`Title (${label})`}
            placeholder="Title"
            defaultValue={text("title", l)}
            required={l === "en"}
            maxLength={140}
            dir={l === "ar" ? "rtl" : undefined}
            style={input}
          />
          <textarea
            name={`body_${l}`}
            aria-label={`Body (${label})`}
            placeholder="Body (markdown)"
            defaultValue={text("body", l)}
            rows={4}
            maxLength={4000}
            dir={l === "ar" ? "rtl" : undefined}
            style={input}
          />
        </fieldset>
      ))}
      <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
        <input
          name="reason"
          aria-label="Reason for saving"
          placeholder="Reason"
          required
          minLength={5}
          style={{ ...input, flex: 1, minWidth: 160 }}
        />
        <button type="submit" style={button}>
          {row ? "Save rule" : "Add rule"}
        </button>
      </div>
    </form>
  );
}
