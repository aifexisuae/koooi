"use client";

import { startTransition, useActionState, useState, type FormEvent } from "react";

import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";

import {
  saveProfile,
  sendCode,
  signInWithGoogle,
  verifyCode,
  type FormState,
} from "./actions";

type AuthText = Messages["auth"];
type AccountText = Messages["account"];

const input =
  "min-h-13 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 text-base focus:border-primary";
const button =
  "min-h-13 w-full rounded-2xl bg-primary px-4 py-3 font-bold text-on-primary shadow-[0_6px_16px_rgb(0_87_184/0.25)] hover:brightness-110 disabled:opacity-60";
const secondary =
  "min-h-13 w-full rounded-2xl border-[1.5px] border-line bg-white px-4 py-3 font-bold hover:border-primary";

/**
 * Submits through the action without React's automatic form reset, so a
 * validation error keeps what the person typed.
 */
function useFormAction(
  fn: (state: FormState, form: FormData) => Promise<FormState>,
) {
  const [state, action, pending] = useActionState(fn, undefined);
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    startTransition(() => action(data));
  };
  return { state, onSubmit, pending };
}

function ErrorText({ state, errors }: { state: FormState; errors: AuthText["errors"] }) {
  if (!state?.error) return null;
  return (
    <p role="alert" className="text-sm text-danger">
      {errors[state.error]}
    </p>
  );
}

export function EmailForm({ locale, t }: { locale: Locale; t: AuthText }) {
  const { state, onSubmit, pending } = useFormAction(sendCode);
  const [email, setEmail] = useState(state?.values?.email ?? "");
  return (
    <form method="post" onSubmit={onSubmit} className="flex flex-col gap-3">
      <input type="hidden" name="locale" value={locale} />
      <label htmlFor="email" className="text-sm font-semibold text-muted">
        {t.email}
      </label>
      <input
        id="email"
        name="email"
        type="email"
        dir="ltr"
        autoComplete="email"
        required
        maxLength={254}
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        className={input}
      />
      <ErrorText state={state} errors={t.errors} />
      <button type="submit" disabled={pending} className={button}>
        {pending ? t.sending : t.sendCode}
      </button>
    </form>
  );
}

export function GoogleForm({ locale, t }: { locale: Locale; t: AuthText }) {
  return (
    <form action={signInWithGoogle}>
      <input type="hidden" name="locale" value={locale} />
      <button
        type="submit"
        className={`${secondary} flex items-center justify-center gap-3`}
      >
        <GoogleMark />
        {t.google}
      </button>
    </form>
  );
}

/** Google's "G" in its own colours, as its sign-in branding asks for. */
function GoogleMark() {
  return (
    <svg viewBox="0 0 48 48" aria-hidden="true" className="size-5 shrink-0">
      <path
        fill="#EA4335"
        d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"
      />
      <path
        fill="#4285F4"
        d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"
      />
      <path
        fill="#FBBC05"
        d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"
      />
      <path
        fill="#34A853"
        d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"
      />
    </svg>
  );
}

export function CodeForm({
  locale,
  email,
  t,
}: {
  locale: Locale;
  email: string;
  t: AuthText;
}) {
  const { state, onSubmit, pending } = useFormAction(verifyCode);
  return (
    <form method="post" onSubmit={onSubmit} className="flex flex-col gap-3">
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="email" value={email} />
      <label htmlFor="code" className="text-sm font-semibold text-muted">
        {t.code}
      </label>
      <input
        id="code"
        name="code"
        inputMode="numeric"
        autoComplete="one-time-code"
        dir="ltr"
        pattern="[0-9 ]{6,12}"
        required
        className={`${input} tracking-widest`}
      />
      <ErrorText state={state} errors={t.errors} />
      <button type="submit" disabled={pending} className={button}>
        {pending ? t.verifying : t.verify}
      </button>
    </form>
  );
}

export type RegionOption = { id: string; name: string };

export function ProfileForm({
  locale,
  t,
  errors,
  languages,
  regions,
  initial,
  firstRun,
  askAdult,
}: {
  locale: Locale;
  t: AccountText;
  errors: AuthText["errors"];
  languages: Record<Locale, string>;
  regions: RegionOption[];
  initial: { displayName: string; regionId: string; locale: Locale };
  firstRun: boolean;
  askAdult: boolean;
}) {
  const { state, onSubmit, pending } = useFormAction(saveProfile);
  // Controlled fields seeded from the last submission: the form can be
  // remounted when the action returns, and must keep what the person entered.
  const last = state?.values;
  const [displayName, setDisplayName] = useState(last?.displayName ?? initial.displayName);
  const [regionId, setRegionId] = useState(last?.regionId ?? initial.regionId);
  const [preferredLocale, setPreferredLocale] = useState<Locale>(
    (last?.preferredLocale as Locale | undefined) ?? initial.locale,
  );
  const [acceptTerms, setAcceptTerms] = useState(false);
  const [adult, setAdult] = useState(false);
  return (
    <form method="post" onSubmit={onSubmit} className="flex flex-col gap-4">
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="firstRun" value={firstRun ? "1" : "0"} />

      <div className="flex flex-col gap-2">
        <label htmlFor="displayName" className="text-sm font-semibold text-muted">
          {t.displayName}
        </label>
        <input
          id="displayName"
          name="displayName"
          required
          maxLength={60}
          value={displayName}
          onChange={(e) => setDisplayName(e.target.value)}
          autoComplete="nickname"
          className={input}
        />
      </div>

      <div className="flex flex-col gap-2">
        <label htmlFor="regionId" className="text-sm font-semibold text-muted">
          {t.district}
        </label>
        <select
          id="regionId"
          name="regionId"
          required
          value={regionId}
          onChange={(e) => setRegionId(e.target.value)}
          className={input}
        >
          <option value="">{t.chooseDistrict}</option>
          {regions.map((r) => (
            <option key={r.id} value={r.id}>
              {r.name}
            </option>
          ))}
        </select>
      </div>

      <div className="flex flex-col gap-2">
        <label htmlFor="preferredLocale" className="text-sm font-semibold text-muted">
          {t.language}
        </label>
        <select
          id="preferredLocale"
          name="preferredLocale"
          value={preferredLocale}
          onChange={(e) => setPreferredLocale(e.target.value as Locale)}
          className={input}
        >
          {(Object.keys(languages) as Locale[]).map((l) => (
            <option key={l} value={l} lang={l}>
              {languages[l]}
            </option>
          ))}
        </select>
      </div>

      {firstRun && (
        <label className="flex items-start gap-3">
          <input
            type="checkbox"
            name="acceptTerms"
            required
            checked={acceptTerms}
            onChange={(e) => setAcceptTerms(e.target.checked)}
            className="mt-1 size-5"
          />
          <span>
            {t.acceptTerms}{" "}
            <a className="underline" href={`/${locale}/legal/terms`} target="_blank" rel="noopener">
              {t.termsLink}
            </a>{" "}
            ·{" "}
            <a className="underline" href={`/${locale}/legal/privacy`} target="_blank" rel="noopener">
              {t.privacyLink}
            </a>
          </span>
        </label>
      )}
      {firstRun && askAdult && (
        <label className="flex items-start gap-3">
          <input
            type="checkbox"
            name="adult"
            required
            checked={adult}
            onChange={(e) => setAdult(e.target.checked)}
            className="mt-1 size-5"
          />
          <span>{t.adult}</span>
        </label>
      )}

      <ErrorText state={state} errors={errors} />
      <button type="submit" disabled={pending} className={button}>
        {pending ? t.saving : t.save}
      </button>
    </form>
  );
}
