import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Suspense } from "react";

import { getLocale, getMessages } from "@/i18n/messages";
import { getCurrentUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

import { EmailForm, GoogleForm } from "../forms";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  return { title: t.auth.signInTitle };
}

export default async function SignInPage({
  searchParams,
}: PageProps<"/[locale]/sign-in">) {
  const t = await getMessages();
  if (!authEnabled) {
    return (
      <>
        <h1 className="text-2xl font-bold">{t.auth.unavailableTitle}</h1>
        <p>{t.auth.unavailableBody}</p>
      </>
    );
  }
  return (
    <>
      <h1 className="text-2xl font-bold">{t.auth.signInTitle}</h1>
      <p>{t.auth.signInIntro}</p>
      <Suspense fallback={null}>
        <SignInOptions searchParams={searchParams} />
      </Suspense>
    </>
  );
}

async function SignInOptions({
  searchParams,
}: {
  searchParams: PageProps<"/[locale]/sign-in">["searchParams"];
}) {
  const locale = await getLocale();
  const t = await getMessages();
  if (await getCurrentUser()) redirect(`/${locale}/account`);

  const { error } = await searchParams;
  const errorKey =
    typeof error === "string" && error in t.auth.errors
      ? (error as keyof typeof t.auth.errors)
      : null;

  const supabase = await createClient();
  const { data: flags } = await supabase.rpc("get_flags", {});
  const googleOn = flags?.some((f) => f.key === "auth.google_web" && f.enabled);

  return (
    <div className="flex flex-col gap-4">
      {errorKey && (
        <p role="alert" className="text-sm text-[#a4262c]">
          {t.auth.errors[errorKey]}
        </p>
      )}
      <EmailForm locale={locale} t={t.auth} />
      {googleOn && (
        <>
          <p className="text-center text-sm opacity-75">{t.auth.orDivider}</p>
          <GoogleForm locale={locale} t={t.auth} />
        </>
      )}
    </div>
  );
}
