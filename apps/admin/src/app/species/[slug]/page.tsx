import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { Suspense } from "react";

import { authEnabled } from "@/lib/config";
import { requireStaff } from "@/lib/staff";
import { createClient } from "@/lib/supabase";

import { saveSpeciesName } from "../../actions";
import { Alert, button, colours, input } from "../../ui";

const LANGUAGES: Record<string, string> = {
  ml: "Malayalam",
  en: "English",
  hi: "Hindi",
  ar: "Arabic (right to left)",
};

/** Curator page: a species' names and descriptions in all four languages. */
export default function SpeciesNamesPage({ params, searchParams }: PageProps<"/species/[slug]">) {
  if (!authEnabled) redirect("/");
  return (
    <Suspense fallback={<p style={{ padding: 24 }}>Loading…</p>}>
      <Editor params={params} searchParams={searchParams} />
    </Suspense>
  );
}

async function Editor({
  params,
  searchParams,
}: {
  params: PageProps<"/species/[slug]">["params"];
  searchParams: PageProps<"/species/[slug]">["searchParams"];
}) {
  const staff = await requireStaff();
  if (!staff.roles.includes("admin") && !staff.roles.includes("curator")) redirect("/");
  const { slug } = await params;
  const { saved, error } = await searchParams;
  const supabase = await createClient();
  const { data: names, error: readError } = await supabase.rpc("admin_species_names", {
    p_slug: slug,
  });
  if (readError || !names || names.length === 0) notFound();

  return (
    <main style={{ maxWidth: 760, margin: "0 auto", padding: 24, color: colours.ink }}>
      <p style={{ margin: 0 }}>
        <Link href="/#species">← Back to the dashboard</Link>
      </p>
      <h1 style={{ marginBottom: 4 }}>Names for {slug}</h1>
      <p style={{ color: colours.muted, marginTop: 0 }}>
        Each change needs a reason and is recorded in the audit log. Names were machine-drafted; check them with a native
        speaker.
      </p>
      {saved && <p role="status">Saved the {LANGUAGES[String(saved)] ?? "new"} name.</p>}
      {error === "reason" && <Alert>Give a reason of at least 5 characters.</Alert>}
      {error === "invalid" && <Alert>Names need 1 to 80 characters.</Alert>}
      {error === "denied" && <Alert>The database refused that change.</Alert>}
      <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
        {names.map((n) => (
          <form
            key={n.locale}
            action={saveSpeciesName}
            dir={n.locale === "ar" ? "rtl" : "ltr"}
            lang={n.locale}
            style={{
              display: "flex",
              flexDirection: "column",
              gap: 8,
              padding: 16,
              borderRadius: 12,
              border: `1px solid ${colours.line}`,
            }}
          >
            <h2 style={{ margin: 0, fontSize: 16 }} lang="en" dir="ltr">
              {LANGUAGES[n.locale] ?? n.locale}
              {!n.common_name && <span style={{ color: colours.danger }}> · missing</span>}
            </h2>
            <input type="hidden" name="slug" value={slug} />
            <input type="hidden" name="locale" value={n.locale} />
            <label style={{ display: "flex", flexDirection: "column", gap: 4 }}>
              <span lang="en">Common name</span>
              <input
                name="common_name"
                defaultValue={n.common_name ?? ""}
                required
                maxLength={80}
                style={input}
              />
            </label>
            <label style={{ display: "flex", flexDirection: "column", gap: 4 }}>
              <span lang="en">Description (optional)</span>
              <textarea
                name="description"
                defaultValue={n.description ?? ""}
                maxLength={2000}
                rows={3}
                style={input}
              />
            </label>
            <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }} lang="en" dir="ltr">
              <input
                name="reason"
                aria-label={`Reason for the ${LANGUAGES[n.locale]} change`}
                placeholder="Reason"
                required
                minLength={5}
                style={{ ...input, flex: 1, minWidth: 160 }}
              />
              <button type="submit" style={button}>
                Save {LANGUAGES[n.locale]?.split(" ")[0]}
              </button>
            </div>
          </form>
        ))}
      </div>
    </main>
  );
}
