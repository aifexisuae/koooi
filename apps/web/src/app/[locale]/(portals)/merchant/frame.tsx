import type { ReactNode } from "react";

import { SiteFooter, SiteHeader } from "@/components/site-header";
import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";

/** Same site shell as account pages, wider for portal tables. */
export function MerchantFrame({
  locale,
  t,
  children,
}: {
  locale: Locale;
  t: Messages;
  children: ReactNode;
}) {
  return (
    <>
      <SiteHeader locale={locale} t={t} />
      <main id="main" className="mx-auto flex w-full max-w-6xl flex-1 flex-col gap-6 px-4 py-6">
        {children}
      </main>
      <SiteFooter locale={locale} t={t} />
    </>
  );
}

export const field =
  "min-h-12 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary";
export const primaryButton =
  "min-h-12 self-start rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110";
export const plainButton =
  "min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-4 font-semibold hover:bg-neutral-50";
export const card = "flex flex-col gap-3 rounded-card bg-white p-4 shadow-soft";

export function Field({ label, children }: { label: string; children: ReactNode }) {
  return (
    <label className="flex flex-col gap-2">
      <span className="text-sm font-semibold text-muted">{label}</span>
      {children}
    </label>
  );
}

export function Check({ name, label, defaultChecked }: { name: string; label: string; defaultChecked?: boolean }) {
  return (
    <label className="flex min-h-12 items-center gap-2">
      <input type="checkbox" name={name} defaultChecked={defaultChecked} className="h-5 w-5" />
      {label}
    </label>
  );
}
