import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { deleteCatch, saveCatch } from "./actions";
import { DiaryInsights, type Insights } from "./insights";
import { TimezoneField } from "./timezone-field";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.diaryPage.title };
}

const input =
  "min-h-12 w-full rounded border border-current/40 bg-transparent px-3 py-2";

type Stats = Insights & {
  released: number;
  heaviest_g: number | null;
  species?: number;
};

/** The signed-in angler's private diary (FR-05, FR-17) from the backend. */
export default async function DiaryPage({
  searchParams,
}: PageProps<"/[locale]/diary">) {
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
    <Suspense
      fallback={<h1 className="text-2xl font-bold">{t.diaryPage.title}</h1>}
    >
      <DiaryBody searchParams={searchParams} />
    </Suspense>
  );
}

async function DiaryBody({
  searchParams,
}: {
  searchParams: PageProps<"/[locale]/diary">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const d = t.diaryPage;
  await requireUser(locale);
  const supabase = await createClient();
  const [
    { data: catches },
    { data: stats },
    { data: species },
    { data: spots },
  ] = await Promise.all([
    supabase.rpc("list_my_catches", { p_locale: locale }),
    supabase.rpc("my_diary_stats", { p_locale: locale }),
    supabase.rpc("list_species", { p_locale: locale }),
    supabase.rpc("list_my_spots", {}),
  ]);
  const s = (stats ?? null) as Stats | null;
  const spotNames = new Map((spots ?? []).map((p) => [p.id, p.label]));
  const { saved, deleted, error } = await searchParams;
  const fmtDate = new Intl.DateTimeFormat(locale, {
    dateStyle: "medium",
    timeStyle: "short",
    numberingSystem: "latn",
  });
  const fmtNum = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 2,
    numberingSystem: "latn",
  });
  const status = saved ? d.saved : deleted ? d.deleted : null;
  const problem =
    error === "invalid" ? d.errorInvalid : error ? d.errorSave : null;

  return (
    <>
      <header>
        <h1 className="text-2xl font-bold">{d.title}</h1>
        <p className="text-sm opacity-75">{d.privateNote}</p>
      </header>
      {status && <p role="status">{status}</p>}
      {problem && (
        <p role="alert" className="font-semibold text-danger">
          {problem}
        </p>
      )}

      {s && (
        <dl className="grid grid-cols-2 gap-2 text-center sm:grid-cols-4">
          <div className="rounded-card border border-neutral-100 p-2">
            <dt className="text-sm">{d.statCatches}</dt>
            <dd className="text-2xl font-bold">{s.catches}</dd>
          </div>
          <div className="rounded-card border border-neutral-100 p-2">
            <dt className="text-sm">{d.statReleased}</dt>
            <dd className="text-2xl font-bold">{s.released}</dd>
          </div>
          <div className="rounded-card border border-neutral-100 p-2">
            <dt className="text-sm">{d.statSpecies}</dt>
            <dd className="text-2xl font-bold">{s.species ?? 0}</dd>
          </div>
          <div className="rounded-card border border-neutral-100 p-2">
            <dt className="text-sm">{d.statHeaviest}</dt>
            <dd className="text-2xl font-bold">
              {s.heaviest_g ? `${fmtNum.format(s.heaviest_g / 1000)} kg` : "–"}
            </dd>
          </div>
        </dl>
      )}

      {s && (
        <DiaryInsights
          stats={s}
          t={t}
          formatKg={(g) => `${fmtNum.format(g / 1000)} kg`}
        />
      )}

      <section aria-labelledby="catches" className="flex flex-col gap-2">
        <h2 id="catches" className="text-xl font-semibold">
          {d.catches}
        </h2>
        {(catches ?? []).length === 0 && <p>{d.empty}</p>}
        <ul className="flex flex-col gap-2">
          {(catches ?? []).map((c) => (
            <li
              key={c.id}
              className="rounded-card border border-neutral-100 bg-surface p-3"
            >
              <p className="font-semibold">
                {c.species_name ?? d.unknownSpecies}
              </p>
              <p className="text-sm">
                {[
                  fmtDate.format(new Date(c.caught_at)),
                  c.spot_id ? spotNames.get(c.spot_id) : null,
                  c.weight_g ? `${fmtNum.format(c.weight_g / 1000)} kg` : null,
                  c.length_mm ? `${fmtNum.format(c.length_mm / 10)} cm` : null,
                  c.released ? d.released : null,
                ]
                  .filter(Boolean)
                  .join(" · ")}
              </p>
              {c.story && <p className="mt-1 text-sm">{c.story}</p>}
              <form action={deleteCatch} className="mt-2">
                <input type="hidden" name="locale" value={locale} />
                <input type="hidden" name="id" value={c.id} />
                <button
                  type="submit"
                  className="min-h-11 text-sm font-semibold underline"
                >
                  {d.delete}
                </button>
              </form>
            </li>
          ))}
        </ul>
      </section>

      <section aria-labelledby="log" className="flex flex-col gap-3">
        <h2 id="log" className="text-xl font-semibold">
          {d.logTitle}
        </h2>
        <form action={saveCatch} className="flex flex-col gap-3">
          <input type="hidden" name="locale" value={locale} />
          <input type="hidden" name="client_uuid" value={crypto.randomUUID()} />
          <TimezoneField fallback={-330} />
          <label className="flex flex-col gap-1">
            <span className="font-medium">{d.species}</span>
            <select name="species" className={input} defaultValue="">
              <option value="">{d.unknownSpecies}</option>
              {(species ?? []).map((sp) => (
                <option key={sp.slug} value={sp.slug}>
                  {sp.common_name}
                </option>
              ))}
            </select>
          </label>
          <label className="flex flex-col gap-1">
            <span className="font-medium">{d.when}</span>
            <input
              type="datetime-local"
              name="caught_at"
              required
              className={input}
            />
          </label>
          <label className="flex flex-col gap-1">
            <span className="font-medium">{d.spot}</span>
            <select name="spot" className={input} defaultValue="">
              <option value="">{d.noSpot}</option>
              {(spots ?? []).map((p) => (
                <option key={p.id} value={p.id}>
                  {p.label}
                </option>
              ))}
            </select>
          </label>
          <div className="grid grid-cols-2 gap-3">
            <label className="flex flex-col gap-1">
              <span className="font-medium">{d.weightKg}</span>
              <input name="weight_kg" inputMode="decimal" className={input} />
            </label>
            <label className="flex flex-col gap-1">
              <span className="font-medium">{d.lengthCm}</span>
              <input name="length_cm" inputMode="decimal" className={input} />
            </label>
          </div>
          <label className="flex flex-col gap-1">
            <span className="font-medium">{d.bait}</span>
            <input name="bait" maxLength={120} className={input} />
          </label>
          <label className="flex flex-col gap-1">
            <span className="font-medium">{d.story}</span>
            <textarea
              name="story"
              maxLength={2000}
              rows={3}
              className={input}
            />
          </label>
          <label className="flex items-center gap-3">
            <input type="checkbox" name="released" className="size-5" />
            <span>{d.released}</span>
          </label>
          <button
            type="submit"
            className="min-h-12 rounded bg-primary px-4 py-3 font-semibold text-white"
          >
            {d.save}
          </button>
        </form>
      </section>

      <p>
        <Link href={`/${locale}/account`} className="underline">
          {t.account.title}
        </Link>
      </p>
    </>
  );
}
