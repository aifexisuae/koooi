/** Gear types the database accepts (gear_items.category). */
export const gearCategories = [
  "rod",
  "reel",
  "lure",
  "line",
  "hook",
  "net",
  "boat",
  "other",
] as const;

export type GearCategory = (typeof gearCategories)[number];
