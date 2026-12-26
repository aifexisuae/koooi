import type { Metadata } from "next";

import { LanguageSwitch } from "@/components/language-switch";
import { ThemePicker } from "@/components/theme-picker";
import { getLocale, getMessages } from "@/i18n/messages";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.settingsPage.title, robots: { index: false } };
}

/** Colour theme and language. Both stay in this browser. */
export default async function SettingsPage() {
  const locale = await getLocale();
  const t = await getMessages();
  const s = t.settingsPage;
  return (
    <div className="flex max-w-2xl flex-col gap-6">
      <h1 className="text-3xl font-bold">{s.title}</h1>
      <section aria-labelledby="theme-heading" className="flex flex-col gap-2">
        <h2 id="theme-heading" className="text-xl font-semibold">
          {s.colourTheme}
        </h2>
        <p className="text-muted">{s.colourHint}</p>
        <ThemePicker
          legend={s.colourTheme}
          defaultLabel={s.default}
          names={{
            ocean: s.ocean,
            electric: s.electric,
            indigo: s.indigo,
            navy: s.navy,
            premium: s.premium,
          }}
        />
      </section>
      <section aria-labelledby="lang-heading" className="flex flex-col gap-2">
        <h2 id="lang-heading" className="text-xl font-semibold">
          {s.language}
        </h2>
        <LanguageSwitch
          locale={locale}
          label={s.language}
          names={t.languages}
        />
      </section>
    </div>
  );
}
