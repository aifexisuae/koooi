import type { Database } from "@koooi/contracts";

import { moveArticle, saveArticle } from "./actions";
import { button, colours, input } from "./ui";

type Row = Database["public"]["Functions"]["admin_list_articles"]["Returns"][number];
type Texts = Partial<Record<string, { title?: string; summary?: string | null; body?: string }>>;

const LOCALES = [
  ["en", "English (required)"],
  ["ml", "Malayalam"],
  ["hi", "Hindi"],
  ["ar", "Arabic"],
] as const;
const TOPICS = ["guide", "species", "safety", "conservation", "news"];

/** Draft, review and publish articles. A different curator publishes. */
export function ArticlesSection({ rows }: { rows: Row[] }) {
  return (
    <>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Plain text only: separate paragraphs with a blank line. Editing a published article takes it off the site until
        another curator publishes it again.
      </p>
      {rows.length === 0 && <p>No articles yet.</p>}
      <ul style={{ listStyle: "none", padding: 0, margin: 0, display: "flex", flexDirection: "column", gap: 8 }}>
        {rows.map((a) => (
          <li key={a.slug} style={{ padding: 12, borderRadius: 8, background: colours.surface }}>
            <strong>{a.title}</strong>
            <div style={{ color: colours.muted, fontSize: 14 }}>
              {a.slug} · {a.topic} · {a.state} · {(a.languages ?? []).join(", ")}
              {a.edited_by_me && " · last edited by you"}
            </div>
            <form action={moveArticle} style={{ display: "flex", flexWrap: "wrap", gap: 8, marginTop: 8 }}>
              <input type="hidden" name="slug" value={a.slug} />
              <input
                name="reason"
                aria-label={`Reason for ${a.slug}`}
                placeholder="Reason"
                required
                minLength={5}
                style={{ ...input, flex: 1, minWidth: 160 }}
              />
              {a.state === "draft" && (
                <button type="submit" name="action" value="submit" style={button}>
                  Submit for review
                </button>
              )}
              {a.state === "review" && !a.edited_by_me && (
                <button type="submit" name="action" value="publish" style={button}>
                  Publish
                </button>
              )}
              {a.state === "review" && (
                <button type="submit" name="action" value="reject" style={button}>
                  Back to draft
                </button>
              )}
              {a.state !== "archived" && (
                <button type="submit" name="action" value="archive" style={{ ...button, background: colours.danger }}>
                  Archive
                </button>
              )}
            </form>
            <details style={{ marginTop: 8 }}>
              <summary>Edit</summary>
              <ArticleForm slug={a.slug} topic={a.topic} texts={(a.texts ?? {}) as Texts} />
            </details>
          </li>
        ))}
      </ul>
      <h3 style={{ marginBottom: 4 }}>New article</h3>
      <ArticleForm />
    </>
  );
}

function ArticleForm({ slug, topic, texts }: { slug?: string; topic?: string; texts?: Texts }) {
  return (
    <form action={saveArticle} style={{ display: "grid", gap: 8, marginTop: 8 }}>
      <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
        {slug ? (
          <input type="hidden" name="slug" value={slug} />
        ) : (
          <input
            name="slug"
            aria-label="Slug"
            placeholder="slug-like-this"
            required
            pattern="[a-z0-9]+(-[a-z0-9]+)*"
            maxLength={80}
            style={input}
          />
        )}
        <select name="topic" aria-label="Topic" defaultValue={topic ?? "guide"} style={input}>
          {TOPICS.map((t) => (
            <option key={t} value={t}>
              {t}
            </option>
          ))}
        </select>
      </div>
      {LOCALES.map(([l, label]) => (
        <fieldset key={l} style={{ border: `1px solid ${colours.line}`, borderRadius: 8, display: "grid", gap: 6 }}>
          <legend>{label}</legend>
          <input
            name={`title_${l}`}
            aria-label={`Title (${label})`}
            placeholder="Title"
            defaultValue={texts?.[l]?.title ?? ""}
            required={l === "en"}
            maxLength={140}
            dir={l === "ar" ? "rtl" : undefined}
            style={input}
          />
          <input
            name={`summary_${l}`}
            aria-label={`Summary (${label})`}
            placeholder="One-line summary"
            defaultValue={texts?.[l]?.summary ?? ""}
            maxLength={300}
            dir={l === "ar" ? "rtl" : undefined}
            style={input}
          />
          <textarea
            name={`body_${l}`}
            aria-label={`Body (${label})`}
            placeholder="Body"
            defaultValue={texts?.[l]?.body ?? ""}
            required={l === "en"}
            rows={6}
            maxLength={20000}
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
          Save draft
        </button>
      </div>
    </form>
  );
}
