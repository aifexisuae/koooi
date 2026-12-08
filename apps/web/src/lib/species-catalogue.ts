import { cacheLife } from "next/cache";

import type { Locale } from "@/i18n/config";
import { species as sampleSpecies, tx } from "@/prototype/data";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";

export type Habitat = "freshwater" | "brackish" | "marine";

/** One fish for the public catalogue pages (approved species only). */
export type CatalogueFish = {
  slug: string;
  scientific: string;
  common: string;
  malayalam: string | null;
  habitat: Habitat;
  origin: string | null;
  conservation: string | null;
  releaseAdvised: boolean;
  description: string | null;
  /** Names in every language that has one (detail pages only). */
  names: Partial<Record<Locale, string>>;
  aliases: string[];
  colour: string;
  /** True when the backend was unreachable and sample data is shown. */
  sample: boolean;
};

const COLOURS = [
  "#16834F",
  "#3D5AFE",
  "#7B4AE2",
  "#D9381E",
  "#0B7A8F",
  "#1A5CFF",
  "#00796B",
  "#B4308C",
];

function colourFor(slug: string): string {
  let h = 0;
  for (const ch of slug) h = (h * 31 + ch.charCodeAt(0)) >>> 0;
  return COLOURS[h % COLOURS.length];
}

function fromSample(locale: Locale): CatalogueFish[] {
  return sampleSpecies.map((s) => ({
    slug: s.id,
    scientific: s.scientific,
    common: tx(locale, s.common),
    malayalam: s.malayalam,
    habitat: s.habitat,
    origin: null,
    conservation: null,
    releaseAdvised: false,
    description: null,
    names: s.common,
    aliases: [],
    colour: s.colour,
    sample: true,
  }));
}

/**
 * Approved species from the backend, cached for an hour per language.
 * Falls back to the bundled sample list when the backend is not configured
 * or unreachable, so public pages always render.
 */
export async function loadCatalogue(locale: Locale): Promise<CatalogueFish[]> {
  "use cache";
  cacheLife("hours");
  if (!publicDataAvailable) return fromSample(locale);
  const { data, error } = await createPublicClient().rpc("list_species", {
    p_locale: locale,
  });
  if (error || !data || data.length === 0) return fromSample(locale);
  return data.map((s) => ({
    slug: s.slug,
    scientific: s.scientific_name,
    common: s.common_name ?? s.scientific_name,
    malayalam: s.malayalam_name,
    habitat: s.habitat as Habitat,
    origin: s.origin,
    conservation: s.conservation,
    releaseAdvised: s.release_advised,
    description: null,
    names: {},
    aliases: [],
    colour: colourFor(s.slug),
    sample: false,
  }));
}

/** One approved species with names in all languages, or null. */
export async function loadFish(
  slug: string,
  locale: Locale,
): Promise<CatalogueFish | null> {
  "use cache";
  cacheLife("hours");
  if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(slug)) return null;
  if (!publicDataAvailable)
    return fromSample(locale).find((s) => s.slug === slug) ?? null;
  const { data, error } = await createPublicClient().rpc("get_species", {
    p_slug: slug,
    p_locale: locale,
  });
  if (error) return fromSample(locale).find((s) => s.slug === slug) ?? null;
  const s = data?.[0];
  if (!s) return null;
  const names = (s.names ?? {}) as Partial<Record<Locale, string>>;
  return {
    slug: s.slug,
    scientific: s.scientific_name,
    common: s.common_name ?? s.scientific_name,
    malayalam: names.ml ?? null,
    habitat: s.habitat as Habitat,
    origin: s.origin,
    conservation: s.conservation,
    releaseAdvised: s.release_advised,
    description: s.description,
    names,
    aliases: s.aliases ?? [],
    colour: colourFor(s.slug),
    sample: false,
  };
}
