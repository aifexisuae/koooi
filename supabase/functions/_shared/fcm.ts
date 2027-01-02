// Firebase Cloud Messaging, HTTP v1 API (S13-02). Signs a short-lived OAuth
// token from the service account in FCM_SERVICE_ACCOUNT_KEY (an Edge Function
// secret, never in the repository) and sends one message per device token.

export type ServiceAccount = { client_email: string; private_key: string; project_id?: string };

export type PushMessage = {
  token: string;
  title: string;
  body: string;
  data: Record<string, string>;
  link?: string;
};

/// ok: delivered to FCM. dead: FCM no longer knows the token (forget it).
/// Otherwise a transient failure worth retrying.
export type SendResult = { ok: boolean; dead: boolean };

const SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
const TOKEN_URL = "https://oauth2.googleapis.com/token";

let cached: { token: string; expiresAt: number } | null = null;

const b64url = (bytes: Uint8Array) =>
  btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const utf8 = (s: string) => new TextEncoder().encode(s);

function pemToDer(pem: string): ArrayBuffer {
  const body = pem.replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  const raw = atob(body);
  const out = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) out[i] = raw.charCodeAt(i);
  return out.buffer;
}

export function parseServiceAccount(json: string | undefined): ServiceAccount | null {
  if (!json) return null;
  try {
    const sa = JSON.parse(json) as Partial<ServiceAccount>;
    if (typeof sa.client_email !== "string" || typeof sa.private_key !== "string") return null;
    return sa as ServiceAccount;
  } catch {
    return null;
  }
}

async function accessToken(sa: ServiceAccount): Promise<string> {
  const now = Date.now();
  if (cached && cached.expiresAt - 60_000 > now) return cached.token;
  const iat = Math.floor(now / 1000);
  const head = b64url(utf8(JSON.stringify({ alg: "RS256", typ: "JWT" })));
  const claims = b64url(utf8(JSON.stringify({
    iss: sa.client_email,
    scope: SCOPE,
    aud: TOKEN_URL,
    iat,
    exp: iat + 3600,
  })));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(sa.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = new Uint8Array(
    await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, utf8(`${head}.${claims}`)),
  );
  const res = await fetch(TOKEN_URL, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${head}.${claims}.${b64url(signature)}`,
    }),
    signal: AbortSignal.timeout(8000),
  });
  if (!res.ok) throw new Error(`oauth ${res.status}`);
  const body = await res.json() as { access_token?: string; expires_in?: number };
  if (!body.access_token) throw new Error("oauth no token");
  cached = { token: body.access_token, expiresAt: now + (body.expires_in ?? 3600) * 1000 };
  return body.access_token;
}

// FCM answers 404 UNREGISTERED for uninstalled apps and expired tokens, and
// 403 SENDER_ID_MISMATCH for tokens of another Firebase project.
export function isDeadToken(status: number, errorCode: string | undefined): boolean {
  return status === 404 || status === 410 || errorCode === "UNREGISTERED" ||
    errorCode === "SENDER_ID_MISMATCH";
}

export async function sendPush(sa: ServiceAccount, projectId: string, m: PushMessage): Promise<SendResult> {
  const message = {
    token: m.token,
    notification: { title: m.title, body: m.body },
    data: m.data,
    android: { priority: "high", notification: { channel_id: "koooi_default", tag: m.data.kind } },
    apns: { payload: { aps: { sound: "default" } } },
    ...(m.link ? { webpush: { fcm_options: { link: m.link } } } : {}),
  };
  const res = await fetch(`https://fcm.googleapis.com/v1/projects/${encodeURIComponent(projectId)}/messages:send`, {
    method: "POST",
    headers: {
      authorization: `Bearer ${await accessToken(sa)}`,
      "content-type": "application/json",
    },
    body: JSON.stringify({ message }),
    signal: AbortSignal.timeout(8000),
  });
  if (res.ok) return { ok: true, dead: false };
  const err = await res.json().catch(() => null) as
    | { error?: { details?: { errorCode?: string }[] } }
    | null;
  const code = err?.error?.details?.find((d) => d.errorCode)?.errorCode;
  return { ok: false, dead: isDeadToken(res.status, code) };
}
