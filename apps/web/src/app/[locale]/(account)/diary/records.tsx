import type { Messages } from "@/i18n/messages";

type CatchRecord = { catch_id: string; value: number; caught_at: string };

export type FishRecords = {
  slug: string;
  name: string;
  longest: CatchRecord | null;
  heaviest: CatchRecord | null;
};

/** Personal records (F03) from my_records; each links to its catch below. */
export function PersonalRecords({
  records,
  d,
  labels,
  formatDate,
  formatNumber,
}: {
  records: FishRecords[];
  d: Messages["diaryPage"];
  labels: Messages["collectionPage"];
  formatDate: (at: string) => string;
  formatNumber: (n: number) => string;
}) {
  return (
    <section aria-labelledby="records" className="flex flex-col gap-2">
      <h2 id="records" className="text-xl font-semibold">
        {d.recordsTitle}
      </h2>
      <p className="text-sm opacity-75">
        {records.length > 0 ? d.recordsOwn : d.recordsEmpty}
      </p>
      <ul className="grid gap-2 sm:grid-cols-2">
        {records.map((r) => (
          <li
            key={r.slug}
            className="rounded-card border border-neutral-100 bg-surface p-3"
          >
            <h3 className="font-semibold">{r.name}</h3>
            <dl>
              {(
                [
                  [labels.longest, r.longest, 10, "cm"],
                  [labels.heaviest, r.heaviest, 1000, "kg"],
                ] as const
              ).map(
                ([label, best, divide, unit]) =>
                  best && (
                    <div
                      key={unit}
                      className="flex flex-wrap items-center gap-x-2"
                    >
                      <dt className="text-sm opacity-75">{label}</dt>
                      <dd>
                        <a
                          href={`#catch-${best.catch_id}`}
                          className="inline-flex min-h-11 items-center gap-2 underline"
                        >
                          <bdi className="font-semibold">
                            {formatNumber(best.value / divide)} {unit}
                          </bdi>
                          <span className="text-sm">
                            {formatDate(best.caught_at)}
                          </span>
                        </a>
                      </dd>
                    </div>
                  ),
              )}
            </dl>
          </li>
        ))}
      </ul>
    </section>
  );
}
