"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

import { locales, type Locale } from "@/i18n/config";

/** Same page in another language: swaps the first path segment. */
export function LanguageSwitch({
  locale,
  label,
  names,
}: {
  locale: Locale;
  label: string;
  names: Record<Locale, string>;
}) {
  const pathname = usePathname() ?? `/${locale}`;
  const rest = pathname.split("/").slice(2).join("/");
  return (
    <nav aria-label={label}>
      <ul className="flex flex-wrap gap-1">
        {locales.map((l) => (
          <li key={l}>
            <Link
              href={`/${l}${rest ? `/${rest}` : ""}`}
              hrefLang={l}
              lang={l}
              aria-current={l === locale ? "true" : undefined}
              className="inline-flex min-h-12 min-w-12 items-center justify-center rounded-full px-3 text-sm font-semibold hover:bg-white/15 aria-[current=true]:bg-white aria-[current=true]:font-bold aria-[current=true]:text-primary"
            >
              {names[l]}
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}
