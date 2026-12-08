import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { replyTicket } from "../actions";

export const instant = false;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.supportPage.title, robots: { index: false } };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** One of my tickets: the thread, a reply box and close. */
export default async function TicketPage({ params, searchParams }: PageProps<"/[locale]/support/[id]">) {
  const t = await getMessages();
  if (!authEnabled) notFound();
  return (
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.supportPage.title}</h1>}>
      <Thread params={params} searchParams={searchParams} />
    </Suspense>
  );
}

async function Thread({
  params,
  searchParams,
}: Pick<PageProps<"/[locale]/support/[id]">, "params" | "searchParams">) {
  const { id } = await params;
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.supportPage;
  await requireUser(locale);
  if (!UUID.test(id)) notFound();
  const supabase = await createClient();
  const [{ data: tickets }, { data: messages }] = await Promise.all([
    supabase.rpc("my_tickets"),
    supabase.rpc("my_ticket_messages", { p_ticket_id: id }),
  ]);
  const ticket = tickets?.find((k) => k.id === id);
  if (!ticket) notFound();
  const { error } = await searchParams;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short" });
  const states = p.states as Record<string, string>;

  return (
    <div className="mx-auto flex max-w-2xl flex-col gap-4">
      <Link href={`/${locale}/support`} className="text-sm font-semibold text-primary">
        {p.back}
      </Link>
      <header>
        <h1 className="text-2xl font-extrabold">{ticket.subject}</h1>
        <p className="text-sm text-muted">{states[ticket.state] ?? ticket.state}</p>
      </header>
      <ol className="flex flex-col gap-3">
        {(messages ?? []).map((m) => (
          <li
            key={m.id}
            className={`rounded-2xl p-4 ${m.from_staff ? "bg-aqua-100/60" : "bg-white shadow-soft"}`}
          >
            <p className="text-sm font-semibold text-muted">
              {m.from_staff ? p.fromSupport : p.fromYou} · {when.format(new Date(m.created_at))}
            </p>
            <p className="mt-1 whitespace-pre-wrap">{m.body}</p>
          </li>
        ))}
      </ol>
      {error && (
        <p role="alert" className="font-semibold text-danger">
          {p.formError}
        </p>
      )}
      <form action={replyTicket} className="flex flex-col gap-3">
        <input type="hidden" name="locale" value={locale} />
        <input type="hidden" name="id" value={id} />
        <label className="flex flex-col gap-2">
          <span className="text-sm font-semibold text-muted">{p.reply}</span>
          <textarea
            name="body"
            rows={4}
            maxLength={4000}
            className="w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary"
          />
        </label>
        <div className="flex flex-wrap gap-3">
          <button
            type="submit"
            className="min-h-12 rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110"
          >
            {p.send}
          </button>
          {ticket.state !== "closed" && (
            <button
              type="submit"
              name="close"
              value="1"
              formNoValidate
              className="min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-5 font-bold hover:border-primary"
            >
              {p.close}
            </button>
          )}
        </div>
      </form>
    </div>
  );
}
