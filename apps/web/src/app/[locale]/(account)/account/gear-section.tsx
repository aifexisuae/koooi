import { Icon, IconTile } from "@/components/brand";
import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";

import { gearCategories, type GearCategory } from "./gear";
import { saveGear } from "./gear-actions";

type GearText = Messages["gearPage"];

/** One row of my_gear_summary; health and status are worked out there. */
export type GearRow = {
  id: string;
  name: string;
  category: string;
  brand: string | null;
  model: string | null;
  series: string | null;
  purchased_at: string | null;
  maintenance_count: number;
  overdue_count: number;
  due_soon_count: number;
  status: string;
  line: unknown;
};

type Line = { health_pct?: number; status?: string };

const input =
  "min-h-13 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary";

const statusStyle = {
  overdue: "bg-coral-100 text-danger",
  soon: "bg-sun-100 text-warning",
  ok: "bg-leaf-100 text-success",
} as const;

function statusOf(value: unknown): keyof typeof statusStyle {
  return value === "overdue" || value === "soon" ? value : "ok";
}

function Badge({ status, label }: { status: unknown; label: string }) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-bold ${statusStyle[statusOf(status)]}`}
    >
      <span aria-hidden="true" className="size-1.5 rounded-full bg-current" />
      {label}
    </span>
  );
}

function isCategory(c: string): c is GearCategory {
  return (gearCategories as readonly string[]).includes(c);
}

/** The angler's gear on the account page, with a manual add form. */
export function GearSection({
  locale,
  t,
  rows,
  notice,
}: {
  locale: Locale;
  t: GearText;
  rows: GearRow[];
  notice?: "saved" | "error";
}) {
  const date = new Intl.DateTimeFormat(locale, {
    dateStyle: "medium",
    timeZone: "UTC",
  });
  const typeName = (c: string) => t.categories[isCategory(c) ? c : "other"];
  const statusText = (s: unknown) =>
    ({ overdue: t.statusOverdue, soon: t.statusSoon, ok: t.statusOk })[
      statusOf(s)
    ];

  return (
    <section
      id="gear"
      aria-labelledby="gear-t"
      className="mt-8 flex flex-col gap-3 border-t border-neutral-100 pt-6"
    >
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h2 id="gear-t" className="text-xl font-extrabold">
          {t.title}
        </h2>
        {notice === "saved" && (
          <p
            role="status"
            className="inline-flex items-center gap-1 rounded-full bg-leaf-100 px-3 py-1 text-sm font-semibold text-success"
          >
            <Icon name="check" className="size-4" />
            {t.saved}
          </p>
        )}
      </div>
      <p className="text-muted">{t.intro}</p>
      {notice === "error" && (
        <p
          role="alert"
          className="inline-flex items-center gap-2 font-semibold text-danger"
        >
          <Icon name="alert" className="size-5" />
          {t.failed}
        </p>
      )}

      {rows.length === 0 ? (
        <p className="rounded-2xl border-[1.5px] border-dashed border-line p-4 text-muted">
          {t.empty}
        </p>
      ) : (
        <ul className="grid gap-3 lg:grid-cols-2">
          {rows.map((g) => {
            const line = (g.line ?? null) as Line | null;
            const subtitle = [typeName(g.category), g.brand, g.model, g.series]
              .filter(Boolean)
              .join(" · ");
            const due = g.overdue_count + g.due_soon_count;
            return (
              <li
                key={g.id}
                className="flex flex-col gap-2 rounded-2xl border-[1.5px] border-line bg-white p-4"
              >
                <div className="flex items-start gap-3">
                  <IconTile
                    name="hook"
                    tone={g.category === "reel" ? "aqua" : "blue"}
                  />
                  <div className="min-w-0 flex-1">
                    <p className="font-bold break-words">{g.name}</p>
                    <p className="text-sm break-words text-muted">{subtitle}</p>
                  </div>
                  <Badge status={g.status} label={statusText(g.status)} />
                </div>
                <div className="flex flex-wrap gap-2">
                  {g.category === "reel" &&
                    (line ? (
                      <Badge
                        status={line.status}
                        label={t.lineUsed.replace(
                          "{pct}",
                          String(Math.min(100, line.health_pct ?? 0)),
                        )}
                      />
                    ) : (
                      <span className="text-xs font-semibold text-muted">
                        {t.lineNone}
                      </span>
                    ))}
                  {due > 0 ? (
                    <Badge
                      status={g.overdue_count > 0 ? "overdue" : "soon"}
                      label={t.upkeepDue.replace("{count}", String(due))}
                    />
                  ) : (
                    g.maintenance_count > 0 && (
                      <span className="text-xs font-semibold text-muted">
                        {t.upkeepTasks.replace(
                          "{count}",
                          String(g.maintenance_count),
                        )}
                      </span>
                    )
                  )}
                </div>
                {g.purchased_at && (
                  <p className="text-xs text-muted">
                    {t.bought.replace(
                      "{date}",
                      date.format(new Date(`${g.purchased_at}T00:00:00Z`)),
                    )}
                  </p>
                )}
              </li>
            );
          })}
        </ul>
      )}
      <p className="text-sm text-muted">{t.appHint}</p>

      <details className="rounded-2xl border-[1.5px] border-line bg-white p-4 open:pb-5">
        <summary className="cursor-pointer font-bold text-primary">
          {t.addTitle}
        </summary>
        <form action={saveGear} className="mt-4 grid gap-3 sm:grid-cols-2">
          <input type="hidden" name="locale" value={locale} />
          <label className="flex flex-col gap-2 sm:col-span-2">
            <span className="text-sm font-semibold text-muted">{t.name}</span>
            <input
              name="name"
              required
              maxLength={120}
              placeholder={t.namePlaceholder}
              className={input}
            />
          </label>
          <label className="flex flex-col gap-2">
            <span className="text-sm font-semibold text-muted">
              {t.category}
            </span>
            <select name="category" defaultValue="rod" className={input}>
              {gearCategories.map((c) => (
                <option key={c} value={c}>
                  {t.categories[c]}
                </option>
              ))}
            </select>
          </label>
          {(["brand", "model", "series"] as const).map((k) => (
            <label key={k} className="flex flex-col gap-2">
              <span className="text-sm font-semibold text-muted">
                {t[k]} <span className="font-normal">({t.optional})</span>
              </span>
              <input name={k} maxLength={80} className={input} />
            </label>
          ))}
          <label className="flex flex-col gap-2">
            <span className="text-sm font-semibold text-muted">
              {t.purchased} <span className="font-normal">({t.optional})</span>
            </span>
            <input type="date" name="purchased_at" className={input} />
          </label>
          <label className="flex flex-col gap-2">
            <span className="text-sm font-semibold text-muted">
              {t.price} <span className="font-normal">({t.optional})</span>
            </span>
            <input
              name="price_paid"
              inputMode="decimal"
              dir="ltr"
              maxLength={12}
              className={input}
            />
          </label>
          <label className="flex flex-col gap-2 sm:col-span-2">
            <span className="text-sm font-semibold text-muted">
              {t.notes} <span className="font-normal">({t.optional})</span>
            </span>
            <textarea name="notes" rows={2} maxLength={1000} className={input} />
          </label>
          <button
            type="submit"
            className="min-h-13 rounded-2xl bg-primary px-4 py-3 font-bold text-on-primary hover:brightness-110 sm:col-span-2"
          >
            {t.save}
          </button>
        </form>
      </details>
    </section>
  );
}
