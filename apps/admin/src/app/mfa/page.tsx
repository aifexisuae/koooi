import { redirect } from "next/navigation";
import { Suspense } from "react";

import { authEnabled } from "@/lib/config";
import { getStaff } from "@/lib/staff";
import { createClient } from "@/lib/supabase";

import { signOut, verifyFactor } from "../actions";
import { Alert, button, input, Narrow } from "../ui";
import { Enroll } from "./enroll";

/** Second factor is mandatory for every admin session (D-21). */
export default function MfaPage({ searchParams }: PageProps<"/mfa">) {
  if (!authEnabled) redirect("/");
  return (
    <Suspense fallback={<Narrow title="Two-step check">{null}</Narrow>}>
      <MfaBody searchParams={searchParams} />
    </Suspense>
  );
}

async function MfaBody({ searchParams }: { searchParams: PageProps<"/mfa">["searchParams"] }) {
  const staff = await getStaff();
  if (!staff) redirect("/sign-in");
  if (staff.aal === "aal2") redirect("/");
  const supabase = await createClient();
  const { data: factors } = await supabase.auth.mfa.listFactors();
  const verified = factors?.totp.find((f) => f.status === "verified");
  const { error } = await searchParams;
  return (
    <Narrow title="Two-step check">
      {error === "code" && <Alert>That code did not work. Try the newest code.</Alert>}
      {verified ? (
        <form action={verifyFactor} style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          <input type="hidden" name="factor_id" value={verified.id} />
          <label style={{ display: "flex", flexDirection: "column", gap: 4 }}>
            Code from your authenticator app
            <input name="code" inputMode="numeric" autoComplete="one-time-code" required style={input} />
          </label>
          <button type="submit" style={button}>
            Continue
          </button>
        </form>
      ) : (
        <Enroll />
      )}
      <form action={signOut}>
        <button type="submit" style={{ ...button, background: "transparent", color: "inherit", border: "1px solid" }}>
          Sign out
        </button>
      </form>
    </Narrow>
  );
}
