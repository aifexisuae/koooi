import { connection } from "next/server";

import type { Locale } from "@/i18n/config";
import { authEnabled } from "@/lib/supabase/config";
import { createPublicClient, publicDataAvailable } from "@/lib/supabase/public";
import { createClient } from "@/lib/supabase/server";

export type FeedPost = {
  id: string;
  kind: string;
  author_name: string | null;
  district_code: string;
  district_name: string;
  water_type: string | null;
  species_slug: string | null;
  species_name: string | null;
  body: string | null;
  caught_on: string | null;
  weight_g: number | null;
  length_mm: number | null;
  released: boolean | null;
  created_at: string;
  likes: number;
  comments: number;
  liked: boolean;
  following: boolean;
  is_mine: boolean;
  photoUrls: string[];
};

export type FeedFilters = {
  district?: string;
  water?: string;
  species?: string;
  following?: boolean;
  postId?: string;
};

const DISTRICT = /^[A-Z]{2}(-[A-Z0-9]{2,4}){2}$/;
const WATER = /^(backwater|river|sea|reservoir|pond|lake|canal)$/;
const SLUG = /^[a-z0-9]+(-[a-z0-9]+)*$/;

/** Keeps only well-formed filter values from the query string. */
export function cleanFilters(
  raw: Record<string, string | string[] | undefined>,
): FeedFilters {
  const one = (k: string) =>
    typeof raw[k] === "string" ? (raw[k] as string) : undefined;
  const district = one("district");
  const water = one("water");
  const species = one("species");
  return {
    district: district && DISTRICT.test(district) ? district : undefined,
    water: water && WATER.test(water) ? water : undefined,
    species: species && SLUG.test(species) ? species : undefined,
    following: one("following") === "1" || undefined,
  };
}

/**
 * The public community feed. `on` is false while the community.posts flag
 * is off or no backend is configured; the page then shows sample posts.
 * Photos come as short-lived signed links, which the storage policy only
 * grants while the post is public.
 */
export async function loadFeed(
  locale: Locale,
  filters: FeedFilters,
): Promise<{ on: boolean; posts: FeedPost[] }> {
  if (!publicDataAvailable) return { on: false, posts: [] };
  await connection();
  // Signed-in members get their likes, follows and blocks applied.
  const supabase = authEnabled ? await createClient() : createPublicClient();
  const { data: flags } = await supabase.rpc("get_flags", {});
  const on = (flags ?? []).some(
    (f) => f.key === "community.posts" && f.enabled,
  );
  if (!on) return { on: false, posts: [] };
  const { data, error } = await supabase.rpc("get_feed", {
    p_locale: locale,
    p_region_code: filters.district,
    p_water_type: filters.water,
    p_species_slug: filters.species,
    p_following: filters.following,
    p_post_id: filters.postId,
    p_limit: 30,
  });
  if (error || !data) return { on: true, posts: [] };
  const paths = data.flatMap((p) => p.photos ?? []);
  const signed = new Map<string, string>();
  if (paths.length > 0) {
    const { data: urls } = await supabase.storage
      .from("post-photos")
      .createSignedUrls(paths, 3600);
    for (const u of urls ?? [])
      if (u.path && u.signedUrl) signed.set(u.path, u.signedUrl);
  }
  return {
    on: true,
    posts: data.map((p) => ({
      ...p,
      photoUrls: (p.photos ?? [])
        .map((x) => signed.get(x))
        .filter((x): x is string => !!x),
    })),
  };
}
