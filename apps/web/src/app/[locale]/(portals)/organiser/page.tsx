import type { Metadata } from "next";

import { getMessages } from "@/i18n/messages";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.portal.organiserTitle };
}

export default async function Page() {
  const t = await getMessages();
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-4 p-8 text-center">
      <h1 className="text-3xl font-bold">{t.portal.organiserTitle}</h1>
      <p>{t.portal.comingSoon}</p>
    </main>
  );
}
