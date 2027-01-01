import type { Metadata } from "next";
import { cookies, headers } from "next/headers";
import Link from "next/link";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { requireUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { pickTimeZone, TIME_ZONE_COOKIE } from "../time-zone";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.collectionPage.title };
}

type Fish = {
  slug: string;
  name: string;
  malayalam_name: string | null;
  scientific_name: string;
  habitat: "freshwater" | "brackish" | "marine";
  release_advised: boolean;
  count: number;
  first_at: string | null;
  last_at: string | null;
  best_g: number | null;
  best_mm: number | null;
  photo_path: string | null;
};

type Collection = {
  region: string | null;
  total: number;
  caught: number;
  without_place: number;
  regions: { code: string; name: string }[];
  species: Fish[];
};

const input =
  "min-h-12 w-full rounded border border-current/40 bg-transparent px-3 py-2";

const one = (v: string | string[] | undefined) =>
  (Array.isArray(v) ? v[0] : v) ?? "";

/** My Fish Collection (F01): worked out by the backend from the angler's own catches. */
export default async function CollectionPage({
  searchParams,
}: PageProps<"/[locale]/diary/collection">) {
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
      fallback={
        <h1 className="text-2xl font-bold">{t.collectionPage.title}</h1>
      }
    >
      <CollectionBody searchParams={searchParams} />
    </Suspense>
  );
}

async function CollectionBody({
  searchParams,
}: {
  searchParams: PageProps<"/[locale]/diary/collection">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const c = t.collectionPage;
  await requireUser(locale);
  const params = await searchParams;
  const region = one(params.region);
  const show = one(params.show);
  const query = one(params.q).trim();
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("my_collection", {
    p_locale: locale,
    p_region_code: region || undefined,
  });
  const back = (
    <p>
      <Link href={`/${locale}/diary`} className="underline">
        {t.diaryPage.title}
      </Link>
    </p>
  );
  const title = <h1 className="text-2xl font-bold">{c.title}</h1>;
  if (error || !data) {
    return (
      <>
        {title}
        {error?.code === "55000" ? (
          <p>{c.off}</p>
        ) : (
          <p role="alert">
            {c.failed}. {c.failedBody}{" "}
            <Link
              href={`/${locale}/diary/collection`}
              className="font-semibold underline"
            >
              {c.everywhere}
            </Link>
          </p>
        )}
        {back}
      </>
    );
  }
  const collection = data as unknown as Collection;
  const needle = query.toLowerCase();
  const fish = collection.species.filter(
    (f) =>
      (show !== "caught" || f.count > 0) &&
      (show !== "missing" || f.count === 0) &&
      [f.name, f.malayalam_name ?? "", f.scientific_name].some((n) =>
        n.toLowerCase().includes(needle),
      ),
  );
  // The angler's own photos, through links that stop working after an hour.
  const paths = fish.flatMap((f) => (f.photo_path ? [f.photo_path] : []));
  const photos = new Map<string, string>();
  if (paths.length > 0) {
    const { data: urls } = await supabase.storage
      .from("catch-originals")
      .createSignedUrls(paths, 3600);
    for (const u of urls ?? [])
      if (u.path && u.signedUrl) photos.set(u.path, u.signedUrl);
  }
  const timeZone = pickTimeZone(
    (await cookies()).get(TIME_ZONE_COOKIE)?.value,
    (await headers()).get("x-vercel-ip-timezone"),
  );
  const fmtDate = new Intl.DateTimeFormat(locale, {
    dateStyle: "medium",
    timeZone,
    numberingSystem: "latn",
  });
  const fmtNum = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 2,
    numberingSystem: "latn",
  });
  const facts = (f: Fish) =>
    [
      f.first_at && [c.first, fmtDate.format(new Date(f.first_at))],
      f.last_at && [c.latest, fmtDate.format(new Date(f.last_at))],
      f.best_mm && [c.longest, `${fmtNum.format(f.best_mm / 10)} cm`],
      f.best_g && [c.heaviest, `${fmtNum.format(f.best_g / 1000)} kg`],
    ].filter((x): x is string[] => !!x);

  return (
    <>
      <header>
        {title}
        <p className="text-sm opacity-75">{t.diaryPage.privateNote}</p>
      </header>
      <div className="flex flex-col gap-2">
        <p className="text-lg font-semibold">
          {c.progress
            .replace("{caught}", String(collection.caught))
            .replace("{total}", String(collection.total))}
        </p>
        <div aria-hidden="true" className="h-3 rounded bg-neutral-100">
          <div
            className="h-3 rounded bg-primary"
            style={{
              width: `${(collection.caught / Math.max(1, collection.total)) * 100}%`,
            }}
          />
        </div>
        {collection.region && collection.without_place > 0 && (
          <p className="text-sm">
            {c.noPlace.replace("{count}", String(collection.without_place))}
          </p>
        )}
      </div>

      <form method="get" className="grid gap-3 sm:grid-cols-3">
        <label className="flex flex-col gap-1">
          <span className="font-medium">{c.region}</span>
          <select name="region" defaultValue={region} className={input}>
            <option value="">{c.everywhere}</option>
            {collection.regions.map((r) => (
              <option key={r.code} value={r.code}>
                {r.name}
              </option>
            ))}
          </select>
        </label>
        <label className="flex flex-col gap-1">
          <span className="font-medium">{c.show}</span>
          <select name="show" defaultValue={show} className={input}>
            <option value="">{c.all}</option>
            <option value="caught">{c.caught}</option>
            <option value="missing">{c.notCaught}</option>
          </select>
        </label>
        <label className="flex flex-col gap-1">
          <span className="font-medium">{c.search}</span>
          <input
            type="search"
            name="q"
            defaultValue={query}
            maxLength={80}
            className={input}
          />
        </label>
        <button
          type="submit"
          className="min-h-11 justify-self-start rounded-control bg-primary px-4 font-semibold text-on-primary"
        >
          {c.apply}
        </button>
      </form>

      {fish.length === 0 && <p>{c.noMatch}</p>}
      <ul className="grid grid-cols-2 gap-2 sm:grid-cols-3">
        {fish.map((f) => {
          const photo = f.photo_path ? photos.get(f.photo_path) : undefined;
          return (
            <li
              key={f.slug}
              className="flex flex-col gap-1 rounded-card border border-neutral-100 bg-surface p-3"
            >
              {photo ? (
                // A private, short-lived link: not for the image optimiser.
                // eslint-disable-next-line @next/next/no-img-element
                <img
                  src={photo}
                  alt=""
                  loading="lazy"
                  className="h-24 w-full rounded-lg object-cover"
                />
              ) : (
                <div
                  aria-hidden="true"
                  className={`flex h-24 items-center justify-center rounded-lg text-4xl ${f.count > 0 ? "bg-primary" : "bg-neutral-100 opacity-60 grayscale"}`}
                >
                  🐟
                </div>
              )}
              <Link
                href={`/${locale}/species/${f.slug}`}
                className="font-semibold underline"
              >
                {f.name}
              </Link>
              <p className="text-sm">
                {f.count > 0
                  ? c.count.replace("{count}", String(f.count))
                  : c.notCaught}
              </p>
              {f.count > 0 && (
                <dl className="text-sm">
                  {facts(f).map(([label, value]) => (
                    <div key={label} className="flex flex-wrap gap-x-2">
                      <dt className="opacity-75">{label}</dt>
                      <dd>{value}</dd>
                    </div>
                  ))}
                </dl>
              )}
            </li>
          );
        })}
      </ul>
      {back}
    </>
  );
}
