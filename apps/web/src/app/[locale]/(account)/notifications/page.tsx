import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { Icon } from "@/components/brand";
import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { markAllRead, savePrefs } from "./actions";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.notificationsPage.title, robots: { index: false } };
}

/** In-app inbox (FR-17) with per-category opt-out. */
export default async function NotificationsPage({
  searchParams,
}: PageProps<"/[locale]/notifications">) {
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
    <Suspense fallback={<h1 className="text-2xl font-bold">{t.notificationsPage.title}</h1>}>
      <Inbox searchParams={searchParams} />
    </Suspense>
  );
}

async function Inbox({
  searchParams,
}: {
  searchParams: PageProps<"/[locale]/notifications">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const p = t.notificationsPage;
  await requireUser(locale);
  const supabase = await createClient();
  const [{ data: items }, { data: prefs }] = await Promise.all([
    supabase.rpc("my_notifications", { p_limit: 50 }),
    supabase.rpc("my_notification_prefs"),
  ]);
  const { saved } = await searchParams;
  const on = (c: string) => prefs?.find((x) => x.category === c)?.enabled ?? true;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short" });
  const text = (kind: string, count: number) => {
    const k = p.kinds as Record<string, string>;
    if (kind === "like") return count > 1 ? k.like.replace("{count}", String(count)) : k.like_one;
    return k[kind] ?? kind;
  };
  const list = items ?? [];

  return (
    <div className="flex flex-col gap-6">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-3xl font-extrabold">{p.title}</h1>
        {list.some((n) => !n.read) && (
          <form action={markAllRead}>
            <input type="hidden" name="locale" value={locale} />
            <button
              type="submit"
              className="min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-4 font-bold hover:border-primary"
            >
              {p.markAll}
            </button>
          </form>
        )}
      </header>
      {list.length === 0 && <p className="text-muted">{p.empty}</p>}
      <ul className="overflow-hidden rounded-card bg-white shadow-soft">
        {list.map((n) => (
          <li
            key={n.id}
            className="flex items-start gap-3 border-t border-neutral-100 px-4 py-3 first:border-t-0"
          >
            <Icon name="bell" className={`mt-1 size-5 ${n.read ? "text-neutral-300" : "text-primary"}`} />
            <div className="min-w-0 flex-1">
              <p className={n.read ? "" : "font-semibold"}>
                {!n.read && <span className="sr-only">{p.unread}: </span>}
                {text(n.kind, n.count)}
              </p>
              <p className="text-sm text-muted">
                <time dateTime={n.created_at}>{when.format(new Date(n.created_at))}</time>
                {n.ticket_id && (
                  <>
                    {" · "}
                    <Link href={`/${locale}/support/${n.ticket_id}`} className="font-semibold text-primary">
                      {p.viewTicket}
                    </Link>
                  </>
                )}
                {n.post_id && n.kind !== "removed" && (
                  <>
                    {" · "}
                    <Link href={`/${locale}/community/${n.post_id}`} className="font-semibold text-primary">
                      {p.view}
                    </Link>
                  </>
                )}
              </p>
            </div>
          </li>
        ))}
      </ul>
      <section id="settings" aria-labelledby="settings-t" className="flex flex-col gap-3">
        <h2 id="settings-t" className="text-xl font-extrabold">
          {p.settingsTitle}
        </h2>
        {saved && (
          <p role="status" className="font-semibold text-success">
            {p.saved}
          </p>
        )}
        <form action={savePrefs} className="flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
          <input type="hidden" name="locale" value={locale} />
          {(["social", "moderation"] as const).map((c) => (
            <label key={c} className="flex min-h-12 items-center gap-3">
              <input type="checkbox" name={c} defaultChecked={on(c)} className="size-5" />
              <span>{p[c]}</span>
            </label>
          ))}
          <button
            type="submit"
            className="min-h-12 self-start rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110"
          >
            {p.save}
          </button>
        </form>
      </section>
    </div>
  );
}
