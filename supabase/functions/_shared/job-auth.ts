// Server-only callers for the push sender and reminder jobs: the schedule
// (pg_cron through pg_net) or another server function, presenting either
// the service role key or NOTIFY_CRON_SECRET as a bearer token. Members and
// guests are refused. Compared by hash so the check takes the same time.

async function digest(s: string): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s)));
}

async function same(a: string, b: string): Promise<boolean> {
  const [x, y] = await Promise.all([digest(a), digest(b)]);
  let diff = 0;
  for (let i = 0; i < x.length; i++) diff |= x[i] ^ y[i];
  return diff === 0;
}

export async function isJobCaller(req: Request): Promise<boolean> {
  const header = req.headers.get("Authorization") ?? "";
  if (!header.startsWith("Bearer ")) return false;
  const presented = header.slice(7).trim();
  if (presented.length === 0) return false;
  for (const name of ["SUPABASE_SERVICE_ROLE_KEY", "NOTIFY_CRON_SECRET"]) {
    const secret = Deno.env.get(name);
    if (secret && await same(presented, secret)) return true;
  }
  return false;
}

export const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
