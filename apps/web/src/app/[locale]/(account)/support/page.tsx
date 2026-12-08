import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { openTicket } from "./actions";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.supportPage.title, robots: { index: false } };
}

const field =
  "min-h-12 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary";

/** My support tickets and a form to open one (FR-19). */
export default async function SupportPage({ searchParams }: PageProps<"/[locale]/support">) {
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
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.supportPage.title}</h1>}>
      <Tickets searchParams={searchParams} />
    </Suspense>
  );
}

async function Tickets({ searchParams }: { searchParams: PageProps<"/[locale]/support">["searchParams"] }) {
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.supportPage;
  await requireUser(locale);
  const supabase = await createClient();
  const { data: tickets } = await supabase.rpc("my_tickets");
  const { error } = await searchParams;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium" });
  const label = (group: Record<string, string>, key: string) => group[key] ?? key;

  return (
    <div className="flex flex-col gap-6">
      <header>
        <h1 className="text-3xl font-extrabold">{p.title}</h1>
        <p className="mt-1 text-muted">{p.intro}</p>
      </header>
      {(tickets ?? []).length > 0 && (
        <ul className="overflow-hidden rounded-card bg-white shadow-soft">
          {(tickets ?? []).map((k) => (
            <li key={k.id} className="border-t border-neutral-100 first:border-t-0">
              <Link href={`/${locale}/support/${k.id}`} className="flex flex-col gap-1 px-4 py-3 hover:bg-neutral-50">
                <span className="font-semibold">{k.subject}</span>
                <span className="text-sm text-muted">
                  {label(p.categories, k.category)} · {label(p.states, k.state)} ·{" "}
                  {when.format(new Date(k.updated_at))}
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
      <section id="new" aria-labelledby="new-t" className="flex flex-col gap-3">
        <h2 id="new-t" className="text-xl font-extrabold">
          {p.newTitle}
        </h2>
        {error && (
          <p role="alert" className="font-semibold text-danger">
            {error === "limit" ? p.limit : p.formError}
          </p>
        )}
        <form action={openTicket} className="flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
          <input type="hidden" name="locale" value={locale} />
          <label className="flex flex-col gap-2">
            <span className="text-sm font-semibold text-muted">{p.category}</span>
            <select name="category" required defaultValue="app_problem" className={field}>
              {Object.entries(p.categories).map(([k, v]) => (
                <option key={k} value={k}>
                  {v}
                </option>
              ))}
            </select>
          </label>
          <label className="flex flex-col gap-2">
            <span className="text-sm font-semibold text-muted">{p.subject}</span>
            <input name="subject" required minLength={3} maxLength={120} className={field} />
          </label>
          <label className="flex flex-col gap-2">
            <span className="text-sm font-semibold text-muted">{p.message}</span>
            <textarea name="body" required minLength={2} maxLength={4000} rows={5} className={field} />
          </label>
          <p className="text-sm text-muted">{p.privacyNote}</p>
          <button
            type="submit"
            className="min-h-13 self-start rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110"
          >
            {p.send}
          </button>
        </form>
      </section>
    </div>
  );
}
