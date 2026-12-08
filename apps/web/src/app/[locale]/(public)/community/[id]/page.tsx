import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Suspense } from "react";

import { Card } from "@/components/ui";
import type { Locale } from "@/i18n/config";
import { getLocale, getMessages, type Messages } from "@/i18n/messages";
import { getCurrentUser } from "@/lib/auth";
import { loadFeed } from "@/lib/community";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";
import { createPublicClient } from "@/lib/supabase/public";
import { fmtDate } from "@/prototype/format";

import {
  addComment,
  blockAuthor,
  deleteComment,
  reportContent,
  toggleFollow,
  toggleLike,
} from "../actions";
import { PostCard } from "../post-card";

// One post per id, read at request time; never prerendered.
export const instant = false;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const REASONS = [
  "spam",
  "abuse",
  "unsafe",
  "private_info",
  "illegal",
  "other",
] as const;

export async function generateMetadata(): Promise<Metadata> {
  const t = await getMessages();
  // Member posts are not for search engines.
  return {
    title: t.communityPage.title,
    robots: { index: false, follow: false },
  };
}

/** A community post with its comments and member actions (FR-08). */
export default async function PostPage({
  params,
  searchParams,
}: PageProps<"/[locale]/community/[id]">) {
  const locale = await getLocale();
  const t = await getMessages();
  return (
    <Suspense fallback={<p>{t.communityPage.title}</p>}>
      <PostBody
        params={params}
        searchParams={searchParams}
        locale={locale}
        t={t}
      />
    </Suspense>
  );
}

async function PostBody({
  params,
  searchParams,
  locale,
  t,
}: {
  params: PageProps<"/[locale]/community/[id]">["params"];
  searchParams: PageProps<"/[locale]/community/[id]">["searchParams"];
  locale: Locale;
  t: Messages;
}) {
  const { id } = await params;
  if (!UUID.test(id)) notFound();
  const feed = await loadFeed(locale, { postId: id });
  const post = feed.posts[0];
  if (!post) notFound();
  const c = t.communityPage;
  const user = authEnabled ? await getCurrentUser() : null;
  const supabase = authEnabled ? await createClient() : createPublicClient();
  const { data: comments } = await supabase.rpc("get_comments", {
    p_post_id: id,
  });
  const { done, error } = await searchParams;
  const status =
    typeof done === "string" ? (c.done as Record<string, string>)[done] : null;
  const hidden = (name: string, value: string) => (
    <input type="hidden" name={name} value={value} />
  );
  const common = (
    <>
      {hidden("locale", locale)}
      {hidden("post_id", id)}
    </>
  );
  const button =
    "min-h-11 rounded-control border border-neutral-200 px-3 text-sm font-semibold";
  const field =
    "min-h-11 rounded-control border border-neutral-200 bg-surface px-2";

  return (
    <div className="flex max-w-2xl flex-col gap-4">
      <a href={`/${locale}/community`} className="text-sm underline">
        ← {c.title}
      </a>
      {status && <p role="status">{status}</p>}
      {error && (
        <p role="alert" className="font-semibold text-danger">
          {c.errorAction}
        </p>
      )}
      <PostCard post={post} locale={locale} t={t} />

      {user ? (
        <div className="flex flex-wrap gap-2">
          <form action={toggleLike}>
            {common}
            {hidden("on", post.liked ? "0" : "1")}
            <button type="submit" className={button} aria-pressed={post.liked}>
              {post.liked ? c.unlike : c.like}
            </button>
          </form>
          {!post.is_mine && (
            <form action={toggleFollow}>
              {common}
              {hidden("on", post.following ? "0" : "1")}
              <button
                type="submit"
                className={button}
                aria-pressed={post.following}
              >
                {post.following ? c.unfollow : c.follow}
              </button>
            </form>
          )}
        </div>
      ) : (
        <p>
          <a href={`/${locale}/sign-in`} className="font-semibold underline">
            {c.signInToJoin}
          </a>
        </p>
      )}

      <section aria-labelledby="comments-title" className="flex flex-col gap-2">
        <h2 id="comments-title" className="text-xl font-semibold">
          {c.commentsTitle}
        </h2>
        {(comments ?? []).length === 0 && <p>{c.noComments}</p>}
        <ul className="flex flex-col gap-2">
          {(comments ?? []).map((m) => (
            <li key={m.id}>
              <Card>
                <div className="text-sm text-muted">
                  {m.author_name ?? c.anonymous} ·{" "}
                  {fmtDate(locale, m.created_at)}
                </div>
                <p className="mt-1 whitespace-pre-line">{m.body}</p>
                {user && m.is_mine && (
                  <form action={deleteComment} className="mt-1">
                    {common}
                    {hidden("comment_id", m.id)}
                    <button
                      type="submit"
                      className="min-h-11 text-sm underline"
                    >
                      {c.deleteComment}
                    </button>
                  </form>
                )}
                {user && !m.is_mine && (
                  <ModerationForms
                    kind="comment"
                    targetId={m.id}
                    common={common}
                    t={t}
                  />
                )}
              </Card>
            </li>
          ))}
        </ul>
        {user && (
          <form action={addComment} className="flex flex-col gap-2">
            {common}
            <label className="flex flex-col gap-1">
              <span className="font-medium">{c.commentLabel}</span>
              <textarea
                name="body"
                required
                maxLength={1000}
                rows={3}
                className={field}
              />
            </label>
            <button
              type="submit"
              className="min-h-11 self-start rounded-control bg-primary px-4 font-semibold text-on-primary"
            >
              {c.commentSend}
            </button>
          </form>
        )}
      </section>

      {user && !post.is_mine && (
        <section aria-label={c.report} className="flex flex-col gap-2">
          <ModerationForms kind="post" targetId={id} common={common} t={t} />
        </section>
      )}
    </div>
  );
}

/** Report and block, for a post or a comment. */
function ModerationForms({
  kind,
  targetId,
  common,
  t,
}: {
  kind: "post" | "comment";
  targetId: string;
  common: React.ReactNode;
  t: Messages;
}) {
  const c = t.communityPage;
  const field =
    "min-h-11 rounded-control border border-neutral-200 bg-surface px-2";
  return (
    <details className="mt-1 text-sm">
      <summary className="min-h-11 cursor-pointer py-3 underline">
        {c.reportOrBlock}
      </summary>
      <form
        action={reportContent}
        className="mt-2 flex flex-wrap items-end gap-2"
      >
        {common}
        <input type="hidden" name="kind" value={kind} />
        <input type="hidden" name="target_id" value={targetId} />
        <label className="flex flex-col gap-1">
          <span>{c.reportReason}</span>
          <select name="reason" className={field} defaultValue="spam">
            {REASONS.map((r) => (
              <option key={r} value={r}>
                {(c.reasons as Record<string, string>)[r]}
              </option>
            ))}
          </select>
        </label>
        <input
          name="note"
          maxLength={500}
          placeholder={c.reportNote}
          aria-label={c.reportNote}
          className={field}
        />
        <button
          type="submit"
          className="min-h-11 rounded-control border border-neutral-200 px-3 font-semibold"
        >
          {c.report}
        </button>
      </form>
      <form action={blockAuthor} className="mt-2">
        {common}
        <input type="hidden" name="kind" value={kind} />
        <input type="hidden" name="target_id" value={targetId} />
        <button
          type="submit"
          className="min-h-11 rounded-control border border-danger px-3 font-semibold text-danger"
        >
          {c.block}
        </button>
        <span className="ms-2 text-muted">{c.blockNote}</span>
      </form>
    </details>
  );
}
