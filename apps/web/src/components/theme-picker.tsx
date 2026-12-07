"use client";

import { useEffect, useState } from "react";

import {
  defaultThemeId,
  themeIds,
  themeStorageKey,
  themeSwatches,
  type ThemeId,
} from "@/styles/themes";

const isThemeId = (v: unknown): v is ThemeId =>
  typeof v === "string" && (themeIds as readonly string[]).includes(v);

/** Applies a theme to the page and remembers it in this browser only. */
function applyTheme(id: ThemeId) {
  const root = document.documentElement;
  if (id === defaultThemeId) delete root.dataset.theme;
  else root.dataset.theme = id;
  try {
    localStorage.setItem(themeStorageKey, id);
  } catch {
    // Storage may be blocked; the choice then lasts for this page only.
  }
}

export function ThemePicker({
  legend,
  names,
  defaultLabel,
}: {
  legend: string;
  names: Record<ThemeId, string>;
  defaultLabel: string;
}) {
  const [current, setCurrent] = useState<ThemeId>(defaultThemeId);

  useEffect(() => {
    let saved: string | null = null;
    try {
      saved = localStorage.getItem(themeStorageKey);
    } catch {}
    // Reading browser storage after hydration is the documented pattern.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (isThemeId(saved)) setCurrent(saved);
  }, []);

  return (
    <fieldset className="flex flex-col gap-2">
      <legend className="sr-only">{legend}</legend>
      {themeIds.map((id) => {
        const selected = id === current;
        return (
          <label
            key={id}
            data-theme-option={id}
            className={`flex min-h-12 cursor-pointer items-center gap-3 rounded-card border bg-background px-4 py-3 ${
              selected ? "border-2 border-primary" : "border-line"
            }`}
          >
            <input
              type="radio"
              name="theme"
              value={id}
              checked={selected}
              onChange={() => {
                setCurrent(id);
                applyTheme(id);
              }}
              className="size-5 accent-[var(--k-primary)]"
            />
            <span className="flex-1">
              <span className="block font-medium">{names[id]}</span>
              {id === defaultThemeId && (
                <span className="block text-sm text-muted">{defaultLabel}</span>
              )}
            </span>
            <span aria-hidden="true" className="flex gap-1">
              {themeSwatches[id].map((c) => (
                <span
                  key={c}
                  className="size-6 rounded-full border-2 border-background shadow"
                  style={{ background: c }}
                />
              ))}
            </span>
          </label>
        );
      })}
    </fieldset>
  );
}
