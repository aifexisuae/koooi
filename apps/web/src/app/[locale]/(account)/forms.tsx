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
      <button type="submit" className={secondary}>
        {t.google}
      </button>
    </form>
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
