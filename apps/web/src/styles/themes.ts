// Generated from design/tokens/tokens.json by scripts/build-tokens.mjs. Do not edit.

/** Colour themes users can pick in Settings; the first is the default. */
export const themeIds = ["ocean", "electric", "indigo", "navy", "premium"] as const;
export type ThemeId = (typeof themeIds)[number];
export const defaultThemeId: ThemeId = "ocean";
export const themeStorageKey = "koooi-theme";

/** Primary, secondary and accent, for swatches. */
export const themeSwatches: Record<ThemeId, [string, string, string]> = {
  ocean: ["#0057B8", "#007C7C", "#FFC233"],
  electric: ["#1A5CFF", "#00718A", "#FF6A3D"],
  indigo: ["#3A3FD8", "#006E9E", "#FF4FA3"],
  navy: ["#0B3D91", "#006E9E", "#7ED321"],
  premium: ["#007F83", "#00756F", "#FFB547"],
};
