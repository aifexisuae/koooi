import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { Icon } from "@/components/brand";
import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { fill } from "@/prototype/format";

import { updateChecklist } from "../actions";
import { readItems } from "../items";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.checklistPage.title, robots: { index: false } };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** One checklist: tick items with large targets, then "Head out" (S14-02). */
export default async function ChecklistSessionPage(props: PageProps<"/[locale]/checklist/[id]">) {
  const t = await getMessages();
  if (!authEnabled) notFound();
  return (
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.checklistPage.title}</h1>}>
      <Session {...props} />
    </Suspense>
  );
}

async function Session({ params, searchParams }: PageProps<"/[locale]/checklist/[id]">) {
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.checklistPage;
  await requireUser(locale);
  const { id } = await params;
  if (!UUID.test(id)) notFound();
  const supabase = await createClient();
  // RLS returns only my own checklist.
  const { data: s } = await supabase.from("checklist_sessions").select("*").eq("id", id).maybeSingle();
  if (!s) notFound();
  const { error } = await searchParams;
  const items = readItems(s.items, locale);
  const done = items.filter((i) => i.checked).length;
  const hidden = (
    <>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="id" value={s.id} />
    </>
  );
  const at = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short", numberingSystem: "latn" });

  return (
    <div id="top" className="flex flex-col gap-4">
      <Link href={`/${locale}/checklist`} className="text-primary underline-offset-4 hover:underline">
        {p.back}
      </Link>
      <header>
        <h1 className="text-3xl font-extrabold">{s.trip_note ?? s.template_name}</h1>
        <p className="mt-1 text-muted">{fill(p.progress, { done, total: items.length })}</p>
        <progress className="mt-2 h-2 w-full" value={done} max={items.length || 1} />
      </header>
      {error && (
        <p role="alert" className="font-semibold text-danger">
          {p.error}
        </p>
      )}
      <ul className="overflow-hidden rounded-card bg-white shadow-soft">
        {items.map((i) => (
          <li key={i.id} id={i.id} className="border-t border-neutral-100 first:border-t-0">
            <form action={updateChecklist}>
              {hidden}
              <input type="hidden" name="item" value={i.id} />
              <input type="hidden" name="checked" value={i.checked ? "0" : "1"} />
              <button
                type="submit"
                disabled={!!s.completed_at}
                aria-pressed={i.checked}
                className="flex min-h-14 w-full items-center gap-4 px-4 py-3 text-start hover:bg-neutral-50 disabled:cursor-default"
              >
                <span
                  className={`flex size-7 shrink-0 items-center justify-center rounded-md border-2 ${
                    i.checked ? "border-success bg-success text-white" : "border-line"
                  }`}
                >
                  {i.checked && <Icon name="check" className="size-5" />}
                </span>
                <span className={i.checked ? "text-muted line-through" : ""}>{i.label}</span>
              </button>
            </form>
          </li>
        ))}
      </ul>
      {s.completed_at ? (
        <p className="rounded-card bg-leaf-100 p-4 text-center font-semibold">
          {fill(p.headedOut, { when: at.format(new Date(s.completed_at)) })}
        </p>
      ) : (
        <form action={updateChecklist}>
          {hidden}
          <input type="hidden" name="op" value="complete" />
          <button
            type="submit"
            className="min-h-14 w-full rounded-2xl bg-primary px-5 text-lg font-bold text-on-primary hover:brightness-110"
          >
            {p.headOut}
          </button>
        </form>
      )}
      <form action={updateChecklist} className="self-start">
        {hidden}
        <input type="hidden" name="op" value="delete" />
        <button type="submit" className="min-h-12 font-semibold text-danger underline-offset-4 hover:underline">
          {p.delete}
        </button>
      </form>
    </div>
  );
}
