// Push sender shared by send-notification and the reminder jobs (S13-02).
// Claims pending inbox rows (the database hands nothing out while the
// notifications.push flag is off), renders the text in the member's
// language, sends one FCM message per device and reports the outcome:
// delivered to at least one device = sent; otherwise retried up to three
// attempts; tokens FCM no longer knows are forgotten.
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";

import { parseServiceAccount, sendPush } from "./fcm.ts";
import { pushText } from "./push-text.ts";

type Claimed = {
  id: string;
  category: string;
  kind: string;
  count: number;
  payload: Record<string, unknown>;
  subject: string | null;
  locale: string;
  tokens: { token: string; platform: string }[];
};

export type DrainResult = { sent: number; failed: number; dead_tokens: number } | { error: string };

const BATCH = 100;
const MAX_BATCHES = 10;

export async function drainPush(admin: SupabaseClient): Promise<DrainResult> {
  const sa = parseServiceAccount(Deno.env.get("FCM_SERVICE_ACCOUNT_KEY"));
  const projectId = Deno.env.get("FCM_PROJECT_ID") || sa?.project_id;
  // Without credentials nothing is claimed, so no attempt is used up.
  if (!sa || !projectId) return { error: "fcm_not_configured" };
  const webUrl = (Deno.env.get("WEB_URL") ?? "").replace(/\/$/, "");

  const total = { sent: 0, failed: 0, dead_tokens: 0 };
  for (let i = 0; i < MAX_BATCHES; i++) {
    const { data, error } = await admin.rpc("claim_push_batch", { p_limit: BATCH });
    if (error) return { error: "claim_failed" };
    const rows = (data ?? []) as Claimed[];
    if (rows.length === 0) break;

    const sent: string[] = [];
    const failed: string[] = [];
    const dead: string[] = [];
    await Promise.all(rows.map(async (n) => {
      const { title, body } = pushText(n);
      let delivered = false;
      for (const t of n.tokens) {
        try {
          const r = await sendPush(sa, projectId, {
            token: t.token,
            title,
            body,
            data: { id: n.id, kind: n.kind, category: n.category },
            link: webUrl.startsWith("https://") ? `${webUrl}/${n.locale}/notifications` : undefined,
          });
          if (r.ok) delivered = true;
          else if (r.dead) dead.push(t.token);
        } catch {
          // Network error or timeout: retried with the row.
        }
      }
      (delivered ? sent : failed).push(n.id);
    }));

    const { error: finishError } = await admin.rpc("finish_push", {
      p_sent: sent,
      p_failed: failed,
      p_dead_tokens: dead,
    });
    if (finishError) return { error: "finish_failed" };
    total.sent += sent.length;
    total.failed += failed.length;
    total.dead_tokens += dead.length;
    if (rows.length < BATCH) break;
  }
  return total;
}
