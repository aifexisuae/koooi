// Gear scan provider registry (S12-02, FR-21). Each provider turns one
// photo of fishing gear (or its box or label) into a suggestion: brand,
// model, series, category and the specs it can read. The server decides
// which provider runs (begin_gear_scan) after the kill switch, quota and
// budget checks; this file only knows how to call each one. The server
// cleans every suggestion again (finish_gear_scan) before the app sees it.
import Anthropic from "npm:@anthropic-ai/sdk@1.21.0";

export type GearSuggestion = {
  name?: string;
  brand?: string;
  model?: string;
  series?: string;
  category?: string;
  confidence?: number;
  specs?: Record<string, string>;
};

export type GearScanContext = {
  image: Uint8Array;
  mimeType: string;
  model: string;
  timeoutMs: number;
};

export type GearScanProvider = (ctx: GearScanContext) => Promise<GearSuggestion>;

/**
 * Built-in stand-in: no external call and no cost. Picks a sample item
 * deterministically from the image hash so the whole flow (quota, budgets,
 * storing results, the app's review form) can be tested end to end.
 */
const mock: GearScanProvider = async ({ image }) => {
  const samples: GearSuggestion[] = [
    {
      name: "Shimano Stradic FL 4000",
      brand: "Shimano",
      model: "Stradic FL",
      series: "4000",
      category: "reel",
      specs: { gear_ratio: "6.0:1", line_capacity: "12 lb / 180 m" },
    },
    {
      name: "Daiwa Crossfire 702M",
      brand: "Daiwa",
      model: "Crossfire",
      series: "702M",
      category: "rod",
      specs: { length: "7 ft", power: "Medium" },
    },
    {
      name: "Rapala X-Rap 10",
      brand: "Rapala",
      model: "X-Rap",
      series: "10",
      category: "lure",
      specs: { length: "10 cm", weight: "13 g" },
    },
  ];
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", image));
  return { ...samples[digest[0] % samples.length], confidence: 0.5 };
};

const CATEGORIES = ["rod", "reel", "lure", "line", "hook", "net", "boat", "other"];

const schema = {
  type: "object",
  additionalProperties: false,
  required: ["name", "brand", "model", "series", "category", "confidence", "specs"],
  properties: {
    name: { type: "string", description: "Short display name, e.g. 'Shimano Stradic FL 4000'. Empty if unreadable." },
    brand: { type: "string", description: "Maker as printed. Empty if not visible." },
    model: { type: "string", description: "Model or product line as printed. Empty if not visible." },
    series: { type: "string", description: "Size, series or variant code as printed, e.g. '4000' or '702M'. Empty if not visible." },
    category: { type: "string", enum: CATEGORIES },
    confidence: { type: "number", description: "0 to 1: how sure you are of brand and model together." },
    specs: {
      type: "array",
      description: "Specifications printed on the gear, label or box. At most 12.",
      items: {
        type: "object",
        additionalProperties: false,
        required: ["key", "value"],
        properties: {
          key: {
            type: "string",
            description:
              "snake_case English key, e.g. gear_ratio, line_capacity, max_drag, bearings, weight, length, power, action, lure_weight, line_strength",
          },
          value: { type: "string", description: "Value with units, exactly as printed." },
        },
      },
    },
  },
} as const;

const PROMPT = `This photo shows recreational fishing gear, or its box or label, photographed by an angler who wants to add it to their gear list.
Read what is printed or clearly visible and fill in the fields. Report only text you can actually see; leave a field empty rather than guessing a model or a number. Choose the category that best fits (rod, reel, lure, line, hook, net, boat or other).
If the photo does not show fishing gear, leave every text field empty, use category "other" and confidence 0.`;

/**
 * Claude vision. Needs the ANTHROPIC_API_KEY secret on the Edge Function;
 * runs only when an admin has enabled the "anthropic-gear" provider with
 * budgets (owner approval of the spend).
 */
const anthropic: GearScanProvider = async ({ image, mimeType, model, timeoutMs }) => {
  const client = new Anthropic({ timeout: timeoutMs, maxRetries: 1 });
  const response = await client.messages.create({
    model,
    max_tokens: 4000,
    output_config: { effort: "low", format: { type: "json_schema", schema } },
    messages: [
      {
        role: "user",
        content: [
          {
            type: "image",
            source: {
              type: "base64",
              media_type: mimeType as "image/jpeg" | "image/png" | "image/webp",
              data: toBase64(image),
            },
          },
          { type: "text", text: PROMPT },
        ],
      },
    ],
  });
  if (response.stop_reason !== "end_turn") throw new Error(`stop_${response.stop_reason}`);
  const text = response.content.find((b) => b.type === "text");
  if (!text || text.type !== "text") throw new Error("no_text");
  const parsed = JSON.parse(text.text) as {
    name: string;
    brand: string;
    model: string;
    series: string;
    category: string;
    confidence: number;
    specs: { key: string; value: string }[];
  };
  return {
    name: parsed.name,
    brand: parsed.brand,
    model: parsed.model,
    series: parsed.series,
    category: parsed.category,
    confidence: parsed.confidence,
    specs: Object.fromEntries((parsed.specs ?? []).map((s) => [s.key, s.value])),
  };
};

function toBase64(bytes: Uint8Array): string {
  let binary = "";
  for (let i = 0; i < bytes.length; i += 0x8000) {
    binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  }
  return btoa(binary);
}

export const gearProviders: Record<string, GearScanProvider> = {
  "mock-gear": mock,
  "anthropic-gear": anthropic,
};
