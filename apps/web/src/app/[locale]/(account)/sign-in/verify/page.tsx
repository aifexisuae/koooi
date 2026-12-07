import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { authEnabled } from "@/lib/supabase/config";

import { CodeForm } from "../../forms";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.auth.verifyTitle };
}

export default async function VerifyPage({
  searchParams,
}: PageProps<"/[locale]/sign-in/verify">) {
  const t = await getMessages();
  return (
    <>
      <h1 className="text-2xl font-bold">{t.auth.verifyTitle}</h1>
      <Suspense fallback={null}>
        <VerifyBody searchParams={searchParams} />
      </Suspense>
    </>
  );
}

async function VerifyBody({
  searchParams,
}: {
  searchParams: PageProps<"/[locale]/sign-in/verify">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  const { email } = await searchParams;
  if (!authEnabled || typeof email !== "string" || !email.includes("@")) {
    redirect(`/${locale}/sign-in`);
  }
  const [before, after] = t.auth.verifyIntro.split("{email}");
  return (
    <div className="flex flex-col gap-4">
      <p>
        {before}
        <bdi dir="ltr" className="font-medium">
          {email}
        </bdi>
        {after}
      </p>
      <CodeForm locale={locale} email={email} t={t.auth} />
      <Link href={`/${locale}/sign-in`} className="underline underline-offset-4">
        {t.auth.differentEmail}
      </Link>
    </div>
  );
}
