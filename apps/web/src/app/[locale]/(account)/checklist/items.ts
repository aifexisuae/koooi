import type { Locale } from "@/i18n/config";

export type ChecklistItem = { id: string; label: string; checked: boolean };

/** Items from a template or session in [locale], English as fallback. */
export function readItems(items: unknown, locale: Locale): ChecklistItem[] {
  if (!Array.isArray(items)) return [];
  return items.flatMap((raw) => {
    if (!raw || typeof raw !== "object") return [];
    const i = raw as Record<string, unknown>;
    const label = i[`label_${locale}`] ?? i.label_en;
    if (typeof i.id !== "string" || typeof label !== "string") return [];
    return [{ id: i.id, label, checked: (i.checked ?? i.default_checked) === true }];
  });
}

/** A template's name in [locale], English as fallback. */
export function templateName(
  t: { name: string; name_ml: string | null; name_hi: string | null; name_ar: string | null },
  locale: Locale,
): string {
  return (locale === "en" ? null : t[`name_${locale}`]) ?? t.name;
}
