import { Suspense } from "react";

import { authEnabled } from "@/lib/config";

import { sendCode, verifyCode } from "../actions";
import { Alert, button, input, Narrow } from "../ui";

const errors: Record<string, string> = {
  email: "Enter a valid email address.",
  code: "That code did not work. Check it and try again.",
  too_many: "Too many attempts. Wait a few minutes and try again.",
  not_staff: "This account has no staff role. Ask an administrator.",
};

export default function SignInPage({ searchParams }: PageProps<"/sign-in">) {
  if (!authEnabled) {
    return (
      <Narrow title="Sign-in is off">
        <p>Admin sign-in is not enabled for this deployment.</p>
      </Narrow>
    );
  }
  return (
    <Suspense fallback={<Narrow title="Sign in">{null}</Narrow>}>
      <SignInBody searchParams={searchParams} />
    </Suspense>
  );
}

async function SignInBody({ searchParams }: { searchParams: PageProps<"/sign-in">["searchParams"] }) {
  const { sent, error } = await searchParams;
  const email = typeof sent === "string" ? sent : null;
  const message = typeof error === "string" ? errors[error] : undefined;
  return (
    <Narrow title="Sign in">
      {message && <Alert>{message}</Alert>}
      {email ? (
        <form action={verifyCode} style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          <p style={{ margin: 0 }}>
            If <bdi>{email}</bdi> is a staff account, a code is on its way.
          </p>
          <input type="hidden" name="email" value={email} />
          <label style={{ display: "flex", flexDirection: "column", gap: 4 }}>
            Code from the email
            <input name="code" inputMode="numeric" autoComplete="one-time-code" required style={input} />
          </label>
          <button type="submit" style={button}>
            Continue
          </button>
        </form>
      ) : (
        <form action={sendCode} style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          <label style={{ display: "flex", flexDirection: "column", gap: 4 }}>
            Staff email
            <input name="email" type="email" autoComplete="email" required style={input} />
          </label>
          <button type="submit" style={button}>
            Email me a code
          </button>
        </form>
      )}
    </Narrow>
  );
}
