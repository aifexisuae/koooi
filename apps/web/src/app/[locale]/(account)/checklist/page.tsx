import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { Icon, IconTile } from "@/components/brand";
import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { startChecklist } from "./actions";
import { readItems, templateName } from "./items";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.checklistPage.title, robots: { index: false } };
}

const field =
  "min-h-12 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary";

/** Pick a template to start a trip checklist, and my recent ones (S14-02). */
export default async function ChecklistPage({ searchParams }: PageProps<"/[locale]/checklist">) {
  const t = await getMessages();
  if (!authEnabled) {
    return (
      <>
        <h1 className="text-2xl font-bold">{t.auth.unavailableTitle}</h1>
        <p>{t.auth.unavailableBody}</p>
      </>
    );
  }
  return (
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.checklistPage.title}</h1>}>
      <Checklists searchParams={searchParams} />
    </Suspense>
  );
}

async function Checklists({ searchParams }: { searchParams: PageProps<"/[locale]/checklist">["searchParams"] }) {
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.checklistPage;
  await requireUser(locale);
  const supabase = await createClient();
  const [{ data: templates }, { data: sessions }] = await Promise.all([
    supabase.from("checklist_templates").select("*").order("sort_order").order("name"),
    supabase.from("checklist_sessions").select("*").order("created_at", { ascending: false }).limit(30),
  ]);
  const { error } = await searchParams;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", numberingSystem: "latn" });

  return (
    <div className="flex flex-col gap-6">
      <header>
        <h1 className="text-3xl font-extrabold">{p.title}</h1>
        <p className="mt-1 text-muted">{p.intro}</p>
      </header>
      {error && (
        <p role="alert" className="font-semibold text-danger">
          {p.error}
        </p>
      )}
      <ul className="grid gap-3 sm:grid-cols-3">
        {(templates ?? []).map((tpl) => (
          <li key={tpl.id}>
            <form action={startChecklist} className="flex h-full flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
              <input type="hidden" name="locale" value={locale} />
              <input type="hidden" name="template" value={tpl.id} />
              <span className="flex items-center gap-3 text-lg font-bold">
                <IconTile name="check" tone="aqua" />
                {templateName(tpl, locale)}
              </span>
              <span className="text-sm text-muted">
                {fill(p.itemCount, { count: readItems(tpl.items, locale).length })}
              </span>
              <label className="flex flex-col gap-1">
                <span className="text-sm font-semibold text-muted">{p.noteHint}</span>
                <input name="note" maxLength={280} className={field} />
              </label>
              <button
                type="submit"
                className="mt-auto min-h-13 rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110"
              >
                {p.start}
              </button>
            </form>
          </li>
        ))}
      </ul>

      <section aria-labelledby="recent-t" className="flex flex-col gap-3">
        <h2 id="recent-t" className="text-xl font-extrabold">
          {p.recent}
        </h2>
        {(sessions ?? []).length === 0 ? (
          <p className="text-muted">{p.empty}</p>
        ) : (
          <ul className="overflow-hidden rounded-card bg-white shadow-soft">
            {(sessions ?? []).map((s) => {
              const items = readItems(s.items, locale);
              return (
                <li key={s.id} className="border-t border-neutral-100 first:border-t-0">
                  <Link
                    href={`/${locale}/checklist/${s.id}`}
                    className="flex min-h-16 items-center gap-4 px-4 py-3 hover:bg-neutral-50"
                  >
                    <IconTile name="check" tone={s.completed_at ? "leaf" : "sun"} />
                    <span className="flex flex-1 flex-col">
                      <span className="font-semibold">{s.trip_note ?? s.template_name}</span>
                      <span className="text-sm text-muted">
                        {when.format(new Date(s.created_at))} ·{" "}
                        {fill(p.progress, { done: items.filter((i) => i.checked).length, total: items.length })}
                      </span>
                    </span>
                    <Icon name="chevron" flip className="size-5 text-neutral-300" />
                  </Link>
                </li>
              );
            })}
          </ul>
        )}
      </section>
    </div>
  );
}
