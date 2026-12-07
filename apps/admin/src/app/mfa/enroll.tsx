"use client";

import { useState, useTransition } from "react";

import { startEnrollment, verifyFactor, type Enrollment } from "../actions";
import { Alert, button, input } from "../ui";

/** Authenticator set-up: QR code (or key), then the first code. */
export function Enroll() {
  const [state, setState] = useState<Enrollment | null>(null);
  const [pending, start] = useTransition();
  if (!state || "error" in state) {
    return (
      <>
        {state && "error" in state && <Alert>Set-up did not start ({state.error}). Try again.</Alert>}
        <button
          type="button"
          style={button}
          disabled={pending}
          onClick={() => start(async () => setState(await startEnrollment()))}
        >
          Set up an authenticator app
        </button>
      </>
    );
  }
  return (
    <form action={verifyFactor} style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <p style={{ margin: 0 }}>Scan this with your authenticator app, then enter the 6-digit code.</p>
      {/* eslint-disable-next-line @next/next/no-img-element -- data URI from Supabase Auth */}
      <img src={state.qr} alt="Authenticator QR code" width={200} height={200} />
      <p style={{ margin: 0, fontSize: 14 }}>
        Or enter this key: <code style={{ wordBreak: "break-all" }}>{state.secret}</code>
      </p>
      <input type="hidden" name="factor_id" value={state.factorId} />
      <label style={{ display: "flex", flexDirection: "column", gap: 4 }}>
        Code
        <input name="code" inputMode="numeric" autoComplete="one-time-code" required style={input} />
      </label>
      <button type="submit" style={button}>
        Verify and continue
      </button>
    </form>
  );
}
