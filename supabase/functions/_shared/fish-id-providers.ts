// Fish ID provider registry (FR-05, FR-21). Each provider turns image bytes
// into species candidates (slug + confidence). The server decides which
// provider runs (begin_identification) after the kill switch, quota and
// budget checks; this file only knows how to call each one.
// Paid providers are added here only after owner approval of the spend.

export type Candidate = { slug: string; confidence: number };

export type ProviderContext = {
  image: Uint8Array;
  model: string;
  timeoutMs: number;
  /** Approved species slugs the provider may return. */
  catalogue: string[];
};

export type FishIdProvider = (ctx: ProviderContext) => Promise<Candidate[]>;

/**
 * Built-in stand-in: no external call and no cost. Picks three species from
 * the catalogue deterministically from the image hash, so the whole flow
 * (quota, budgets, storing results, UI) can be tested end to end.
 */
const mock: FishIdProvider = async ({ image, catalogue }) => {
  if (catalogue.length === 0) return [];
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", image));
  const picks = new Set<string>();
  for (let i = 0; picks.size < Math.min(3, catalogue.length) && i < digest.length; i++) {
    picks.add(catalogue[digest[i] % catalogue.length]);
  }
  const weights = [0.62, 0.23, 0.09];
  return [...picks].map((slug, i) => ({ slug, confidence: weights[i] ?? 0.05 }));
};

export const providers: Record<string, FishIdProvider> = { mock };
