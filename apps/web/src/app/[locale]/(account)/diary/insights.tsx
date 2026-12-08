import type { Messages } from "@/i18n/messages";

export type Insights = {
  catches: number;
  zero_catch_trips?: number;
  by_species?: {
    slug: string;
    name: string | null;
    count: number;
    best_g: number | null;
  }[];
  by_moon?: { phase: number; count: number }[];
  by_time?: { band: "dawn" | "day" | "dusk" | "night"; count: number }[];
  by_spot?: { spot_id: string; label: string; count: number }[];
};

const moonKeys = [
  "newMoon",
  "waxingCrescent",
  "firstQuarter",
  "waxingGibbous",
  "fullMoon",
  "waningGibbous",
  "lastQuarter",
  "waningCrescent",
] as const;

type Row = { key: string; label: string; count: number; note?: string };

/** Horizontal bars; the number is always shown as text, not by length alone. */
function Bars({ id, title, rows }: { id: string; title: string; rows: Row[] }) {
  if (rows.length === 0) return null;
  const max = Math.max(...rows.map((r) => r.count));
  return (
    <section aria-labelledby={id} className="flex flex-col gap-2">
      <h3 id={id} className="font-semibold">
        {title}
      </h3>
      <ul className="flex flex-col gap-1">
        {rows.map((r) => (
          <li
            key={r.key}
            className="grid grid-cols-[minmax(0,10rem)_1fr_auto] items-center gap-2"
          >
            <span className="truncate text-sm">
              {r.label}
              {r.note && (
                <span className="block text-xs opacity-75">{r.note}</span>
              )}
            </span>
            <span className="h-3 rounded bg-neutral-100" aria-hidden="true">
              <span
                className="block h-3 rounded bg-primary"
                style={{ width: `${Math.max(4, (r.count / max) * 100)}%` }}
              />
            </span>
            <span className="text-sm font-semibold tabular-nums">
              {r.count}
            </span>
          </li>
        ))}
      </ul>
    </section>
  );
}

/** Diary insights (FR-17) from my_diary_stats: computed server-side, owner only. */
export function DiaryInsights({
  stats,
  t,
  formatKg,
}: {
  stats: Insights;
  t: Messages;
  formatKg: (grams: number) => string;
}) {
  const d = t.diaryPage;
  const bands = {
    dawn: d.timeDawn,
    day: d.timeDay,
    dusk: d.timeDusk,
    night: d.timeNight,
  };
  return (
    <section aria-labelledby="insights" className="flex flex-col gap-4">
      <h2 id="insights" className="text-xl font-semibold">
        {d.insightsTitle}
      </h2>
      {stats.catches === 0 ? (
        <p>{d.insightsEmpty}</p>
      ) : (
        <>
          <Bars
            id="by-species"
            title={d.bySpecies}
            rows={(stats.by_species ?? []).map((s) => ({
              key: s.slug,
              label: s.name ?? s.slug,
              count: s.count,
              note: s.best_g
                ? d.best.replace("{weight}", formatKg(s.best_g))
                : undefined,
            }))}
          />
          <Bars
            id="by-moon"
            title={d.byMoon}
            rows={(stats.by_moon ?? []).map((m) => ({
              key: String(m.phase),
              label: t.moon[moonKeys[m.phase] ?? "newMoon"],
              count: m.count,
            }))}
          />
          <Bars
            id="by-time"
            title={d.byTime}
            rows={(stats.by_time ?? []).map((b) => ({
              key: b.band,
              label: bands[b.band] ?? b.band,
              count: b.count,
            }))}
          />
          <Bars
            id="by-spot"
            title={d.bySpot}
            rows={(stats.by_spot ?? []).map((p) => ({
              key: p.spot_id,
              label: p.label,
              count: p.count,
            }))}
          />
        </>
      )}
      {(stats.zero_catch_trips ?? 0) > 0 && (
        <p className="text-sm">
          {d.zeroTrips.replace("{count}", String(stats.zero_catch_trips))}
        </p>
      )}
    </section>
  );
}
