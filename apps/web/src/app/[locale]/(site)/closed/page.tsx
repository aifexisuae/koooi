import type { Metadata } from "next";

import { getMessages } from "@/i18n/messages";
import { LegalNav } from "../legal/legal-document";

export const metadata: Metadata = { robots: { index: false, follow: false } };

/** Shown in place of every page proxy.ts closes (owner, 2 Jan 2027). */
export default async function ClosedPage() {
  const t = await getMessages();
  return (
    <div data-closed className="flex max-w-2xl flex-col gap-5">
      <h1 className="text-3xl font-bold">{t.appOnly.title}</h1>
      <p className="leading-relaxed">{t.appOnly.body}</p>
      <LegalNav />
    </div>
  );
}
