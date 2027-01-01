"use client";

import { startTransition, useActionState, useEffect, useRef, useState, type FormEvent } from "react";

import type { Locale } from "@/i18n/config";
import type { Messages } from "@/i18n/messages";

import {
  saveProfile,
  searchTowns,
  sendCode,
  signInWithGoogle,
  verifyCode,
  type FormState,
  type FoundTown,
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

/** Empty country and position mean the saved home stays as it is. */
type ChosenHome = { name: string; country: string; lat: string; lng: string };

/** The home location: the chosen town, or a search for any in the world. */
function HomeField({
  locale,
  t,
  initial,
}: {
  locale: Locale;
  t: AccountText;
  initial: ChosenHome;
}) {
  const [home, setHome] = useState(initial);
  const [open, setOpen] = useState(!initial.name);
  const [text, setText] = useState("");
  // undefined: nothing searched yet; null: the search failed.
  const [found, setFound] = useState<FoundTown[] | null | undefined>(undefined);
  const [searching, setSearching] = useState(false);
  const timer = useRef<ReturnType<typeof setTimeout>>(undefined);
  const asked = useRef(0);
  useEffect(() => () => clearTimeout(timer.current), []);

  const type = (value: string) => {
    setText(value);
    setFound(undefined);
    clearTimeout(timer.current);
    const mine = ++asked.current;
    const query = value.trim();
    setSearching(query.length >= 2);
    if (query.length < 2) return;
    timer.current = setTimeout(async () => {
      const places = await searchTowns(query, locale).catch(() => null);
      // A later letter has started another search.
      if (mine !== asked.current) return;
      setFound(places);
      setSearching(false);
    }, 400);
  };
  const choose = (p: FoundTown) => {
    setHome({
      name: [...new Set([p.name, p.country])].join(", "),
      country: p.country_code,
      lat: String(p.lat),
      lng: String(p.lng),
    });
    setText("");
    setFound(undefined);
    setOpen(false);
  };

  return (
    <div className="flex flex-col gap-2">
      <input type="hidden" name="homeName" value={home.name} />
      <input type="hidden" name="homeCountry" value={home.country} />
      <input type="hidden" name="homeLat" value={home.lat} />
      <input type="hidden" name="homeLng" value={home.lng} />
      {home.name && (
        <>
          <span className="text-sm font-semibold text-muted">{t.home}</span>
          <div className={`${input} flex items-center justify-between gap-3`}>
            <span>{home.name}</span>
            {!open && (
              <button
                type="button"
                onClick={() => setOpen(true)}
                className="shrink-0 font-bold text-primary underline"
              >
                {t.homeChange}
              </button>
            )}
          </div>
        </>
      )}
      {open && (
        <>
          <label htmlFor="homeSearch" className="text-sm font-semibold text-muted">
            {home.name ? t.homeSearch : t.home}
          </label>
          <input
            id="homeSearch"
            type="search"
            autoComplete="off"
            maxLength={80}
            placeholder={home.name ? undefined : t.homeSearch}
            value={text}
            onChange={(e) => type(e.target.value)}
            onKeyDown={(e) => {
              // Enter searches here; it must not save the form.
              if (e.key === "Enter") e.preventDefault();
            }}
            aria-describedby="homePrivacy"
            className={input}
          />
          <p role="status" className="text-sm text-muted empty:hidden">
            {searching
              ? t.homeSearching
              : found === null
                ? t.homeFailed
                : found?.length === 0
                  ? t.homeNone
                  : ""}
          </p>
          {found && found.length > 0 && (
            <>
              <ul className="overflow-hidden rounded-2xl border-[1.5px] border-line bg-white">
                {found.map((p) => (
                  <li
                    key={`${p.name}|${p.area}|${p.country_code}`}
                    className="border-b border-line last:border-b-0"
                  >
                    <button
                      type="button"
                      onClick={() => choose(p)}
                      className="min-h-13 w-full px-4 py-2 text-start hover:bg-neutral-100"
                    >
                      <span className="block font-semibold">{p.name}</span>
                      <span className="block text-sm text-muted">
                        {[...new Set([p.area, p.country])]
                          .filter((x) => x && x !== p.name)
                          .join(", ")}
                      </span>
                    </button>
                  </li>
                ))}
              </ul>
              <p className="text-xs text-muted">Open-Meteo · GeoNames (CC BY 4.0)</p>
            </>
          )}
          <p id="homePrivacy" className="text-sm text-muted">
            {t.homePrivacy}
          </p>
        </>
      )}
    </div>
  );
}

export function ProfileForm({
  locale,
  t,
  errors,
  languages,
  initial,
  firstRun,
  askAdult,
}: {
  locale: Locale;
  t: AccountText;
  errors: AuthText["errors"];
  languages: Record<Locale, string>;
  initial: { displayName: string; homeName: string; locale: Locale };
  firstRun: boolean;
  askAdult: boolean;
}) {
  const { state, onSubmit, pending } = useFormAction(saveProfile);
  // Controlled fields seeded from the last submission: the form can be
  // remounted when the action returns, and must keep what the person entered.
  const last = state?.values;
  const [displayName, setDisplayName] = useState(last?.displayName ?? initial.displayName);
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

      <HomeField
        locale={locale}
        t={t}
        initial={
          last
            ? {
                name: last.homeName ?? "",
                country: last.homeCountry ?? "",
                lat: last.homeLat ?? "",
                lng: last.homeLng ?? "",
              }
            : { name: initial.homeName, country: "", lat: "", lng: "" }
        }
      />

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
