"use client";

import { useActionState } from "react";

import type { ClaimState } from "./claim";

type Labels = {
  claim: string;
  yourCode: string;
  codeOnce: string;
  useBy: string;
  alreadyClaimed: string;
  claimError: string;
  signInToClaim: string;
};

/** Claim (or new code) button; shows the code once, big and spaced for the counter. */
export function ClaimButton({
  action,
  hidden,
  labels,
  locale,
  signInHref,
}: {
  action: (prev: ClaimState, form: FormData) => Promise<ClaimState>;
  hidden: Record<string, string>;
  labels: Labels;
  locale: string;
  signInHref: string;
}) {
  const [state, run, pending] = useActionState(action, undefined);
  if (state?.ok) {
    const when = state.expiresAt
      ? new Intl.DateTimeFormat(locale, { dateStyle: "medium" }).format(new Date(state.expiresAt))
      : "";
    return (
      <div role="status" className="flex flex-col gap-1 rounded-2xl border-s-4 border-success bg-white p-3">
        <span className="text-sm font-semibold">{labels.yourCode}</span>
        <span dir="ltr" className="font-mono text-3xl font-extrabold tracking-[0.3em]">
          {state.code.slice(0, 4)} {state.code.slice(4)}
        </span>
        {when && <span className="text-sm">{labels.useBy.replace("{date}", when)}</span>}
        <span className="text-sm text-muted">{labels.codeOnce}</span>
      </div>
    );
  }
  return (
    <form action={run} className="flex flex-col gap-2">
      {Object.entries(hidden).map(([k, v]) => (
        <input key={k} type="hidden" name={k} value={v} />
      ))}
      <button
        type="submit"
        disabled={pending}
        className="min-h-12 self-start rounded-2xl bg-primary px-5 font-bold text-on-primary hover:brightness-110 disabled:opacity-60"
      >
        {labels.claim}
      </button>
      {state && !state.ok && (
        <p role="alert" className="text-sm font-semibold text-danger">
          {state.reason === "signin" ? (
            <a href={signInHref} className="underline">
              {labels.signInToClaim}
            </a>
          ) : state.reason === "already" ? (
            labels.alreadyClaimed
          ) : (
            labels.claimError
          )}
        </p>
      )}
    </form>
  );
}
