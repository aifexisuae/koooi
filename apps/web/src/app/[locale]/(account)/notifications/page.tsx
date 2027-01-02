import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { Icon } from "@/components/brand";
import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { webPushConfigured } from "@/lib/push-config";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { markAllRead, savePrefs } from "./actions";
import { PushToggle } from "./push-toggle";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.notificationsPage.title, robots: { index: false } };
}

/**
 * In-app inbox (FR-17) with per-category opt-out. With push on
 * (notifications.push) the reminder categories get switches and this browser
 * can be turned on for push (S13-05).
 */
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
  const [{ data: items }, { data: prefs }, { data: flags }] = await Promise.all([
    supabase.rpc("my_notifications", { p_limit: 50 }),
    supabase.rpc("my_notification_prefs"),
    supabase.rpc("get_flags", {}),
  ]);
  const push = (flags ?? []).some((f) => f.key === "notifications.push" && f.enabled);
  const { saved } = await searchParams;
  const on = (c: string) => prefs?.find((x) => x.category === c)?.enabled ?? true;
  const when = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeStyle: "short" });
  const fill = (s: string, v: Record<string, string | number>) =>
    s.replace(/\{(\w+)\}/g, (_, key: string) => String(v[key] ?? ""));
  const str = (v: unknown) => (typeof v === "string" ? v : "");
  type Item = NonNullable<typeof items>[number];
  const text = (n: Item) => {
    const k = p.kinds as Record<string, string>;
    const d = (n.payload ?? {}) as Record<string, unknown>;
    switch (n.kind) {
      case "like":
        return n.count > 1 ? fill(k.like, { count: n.count }) : k.like_one;
      case "tide_window":
        return fill(k.tide_window, { start: str(d.start), end: str(d.end) });
      case "gear_due": {
        const count = typeof d.count === "number" ? d.count : 1;
        const names = (Array.isArray(d.items) ? d.items : []).map((i: { gear?: unknown; task?: unknown }) =>
          str(i.task) || fill(k.gear_line, { gear: str(i.gear) }),
        );
        return fill(count === 1 ? k.gear_due_one : k.gear_due, { count, names: names.join(", ") });
      }
      case "event_tomorrow":
        return n.subject ? fill(k.event_tomorrow, { club: n.subject, time: str(d.time) }) : k.event_tomorrow_any;
      case "advisory":
        return fill(d.severity === "danger" ? k.advisory_danger : k.advisory_caution, { title: n.subject ?? "" });
      default:
        return k[n.kind] ?? n.kind;
    }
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
                {text(n)}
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
                {n.event_id && (
                  <>
                    {" · "}
                    <Link href={`/${locale}/events/${n.event_id}`} className="font-semibold text-primary">
                      {p.viewEvent}
                    </Link>
                  </>
                )}
                {n.kind === "gear_due" && (
                  <>
                    {" · "}
                    <Link href={`/${locale}/account#gear`} className="font-semibold text-primary">
                      {p.viewGear}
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
        {push && webPushConfigured && (
          <PushToggle
            labels={{
              title: p.push.title,
              body: p.push.body,
              turnOn: p.push.turnOn,
              turnOff: p.push.turnOff,
              on: p.push.on,
              blocked: p.push.blocked,
              unsupported: p.push.unsupported,
              failed: p.push.failed,
            }}
          />
        )}
        {saved && (
          <p role="status" className="font-semibold text-success">
            {p.saved}
          </p>
        )}
        <form action={savePrefs} className="flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft">
          <input type="hidden" name="locale" value={locale} />
          {push && <input type="hidden" name="reminders" value="1" />}
          {(push
            ? (["social", "moderation", "tides", "gear", "clubs", "advisories"] as const)
            : (["social", "moderation"] as const)
          ).map((c) => (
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
