// Fish ID provider registry (FR-05, FR-21). Each provider turns image bytes
// into species candidates (slug + confidence). The server decides which
// provider runs (begin_identification) after the kill switch, quota and
// budget checks; this file only knows how to call each one.
// Paid providers run only when an admin has enabled them with budgets
// (owner approval of the spend).
import Anthropic from "npm:@anthropic-ai/sdk@1.21.0";

import { type ImageType, toBase64 } from "./image-type.ts";

export type Candidate = { slug: string; confidence: number };

export type CatalogueFish = { slug: string; scientific_name: string; common_name: string };

export type ProviderContext = {
  image: Uint8Array;
  mimeType: ImageType;
  model: string;
  timeoutMs: number;
  /** Approved species the provider may return. */
  catalogue: CatalogueFish[];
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
    picks.add(catalogue[digest[i] % catalogue.length].slug);
  }
  const weights = [0.62, 0.23, 0.09];
  return [...picks].map((slug, i) => ({ slug, confidence: weights[i] ?? 0.05 }));
};

const prompt = (catalogue: CatalogueFish[]) =>
  `This photo was taken by a recreational angler who wants to know which fish they caught.
Compare the main fish in the photo with this list (slug | scientific name | common name):
${catalogue.map((s) => `${s.slug} | ${s.scientific_name} | ${s.common_name}`).join("\n")}

Return up to three species from the list that the fish could really be, most likely first, using the slug exactly as written. confidence is 0 to 1: how likely it is that the fish is that species.
If the photo shows no fish, or the fish is a species that is not on the list, return an empty list. Do not pick the nearest-looking species just to give an answer: anglers use this to decide whether a catch is safe or legal to keep.`;

/**
 * Claude vision. Needs the ANTHROPIC_API_KEY secret on the Edge Function;
 * runs only when an admin has enabled the "anthropic-fish" provider with
 * budgets (owner approval of the spend).
 */
const anthropic: FishIdProvider = async ({ image, mimeType, model, timeoutMs, catalogue }) => {
  if (catalogue.length === 0) return [];
  const client = new Anthropic({ timeout: timeoutMs, maxRetries: 1 });
  const response = await client.messages.create({
    model,
    max_tokens: 4000,
    output_config: {
      effort: "low",
      format: {
        type: "json_schema",
        schema: {
          type: "object",
          additionalProperties: false,
          required: ["candidates"],
          properties: {
            candidates: {
              type: "array",
              items: {
                type: "object",
                additionalProperties: false,
                required: ["slug", "confidence"],
                properties: {
                  slug: { type: "string", enum: catalogue.map((s) => s.slug) },
                  confidence: { type: "number" },
                },
              },
            },
          },
        },
      },
    },
    messages: [
      {
        role: "user",
        content: [
          { type: "image", source: { type: "base64", media_type: mimeType, data: toBase64(image) } },
          { type: "text", text: prompt(catalogue) },
        ],
      },
    ],
  });
  if (response.stop_reason !== "end_turn") throw new Error(`stop_${response.stop_reason}`);
  const text = response.content.find((b) => b.type === "text");
  if (!text || text.type !== "text") throw new Error("no_text");
  const parsed = JSON.parse(text.text) as { candidates: Candidate[] };
  return parsed.candidates.slice(0, 3);
};

export const providers: Record<string, FishIdProvider> = { mock, "anthropic-fish": anthropic };
