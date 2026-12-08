"use client";

import { useActionState } from "react";

import type { InviteState } from "../actions";

/** Creates an organiser invite and shows the code once (never in the URL). */
export function InviteButton({
  action,
  club,
  locale,
  labels,
}: {
  action: (prev: InviteState, form: FormData) => Promise<InviteState>;
  club: string;
  locale: string;
  labels: { create: string; shown: string; error: string };
}) {
  const [state, run, pending] = useActionState(action, undefined);
  return (
    <div className="flex flex-col gap-2">
      {state?.ok && (
        <div role="status" className="flex flex-col gap-1 rounded-2xl border-s-4 border-success bg-white p-3">
          <span dir="ltr" className="font-mono text-3xl font-extrabold tracking-[0.3em]">
            {state.code.slice(0, 4)} {state.code.slice(4)}
          </span>
          <span className="text-sm text-muted">{labels.shown}</span>
        </div>
      )}
      {state && !state.ok && (
        <p role="alert" className="text-sm font-semibold text-danger">
          {labels.error}
        </p>
      )}
      <form action={run}>
        <input type="hidden" name="locale" value={locale} />
        <input type="hidden" name="club" value={club} />
        <button
          type="submit"
          disabled={pending}
          className="min-h-12 rounded-2xl border-[1.5px] border-line bg-white px-4 font-semibold hover:bg-neutral-50 disabled:opacity-60"
        >
          {labels.create}
        </button>
      </form>
    </div>
  );
}
