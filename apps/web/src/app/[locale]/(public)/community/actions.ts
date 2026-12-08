"use server";

import { redirect } from "next/navigation";

import { defaultLocale, isLocale, type Locale } from "@/i18n/config";
import { getCurrentUser } from "@/lib/auth";
import { authEnabled } from "@/lib/supabase/config";
import { createClient } from "@/lib/supabase/server";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const REASONS = ["spam", "abuse", "unsafe", "private_info", "illegal", "other"];

function localeFrom(form: FormData): Locale {
  const value = form.get("locale");
  return typeof value === "string" && isLocale(value) ? value : defaultLocale;
}

/**
 * Shared shape of every community action: signed in, a well-formed post id,
 * one RPC, then back to the post page. The database enforces flags, blocks,
 * ownership and limits.
 */
async function act(
  form: FormData,
  run: (
    supabase: Awaited<ReturnType<typeof createClient>>,
    postId: string,
  ) => PromiseLike<{ error: unknown }>,
  done: string,
  leaveTo?: (locale: Locale) => string,
): Promise<void> {
  const locale = localeFrom(form);
  if (!authEnabled || !(await getCurrentUser())) redirect(`/${locale}/sign-in`);
  const postId = String(form.get("post_id") ?? "");
  if (!UUID.test(postId)) redirect(`/${locale}/community`);
  const supabase = await createClient();
  const { error } = await run(supabase, postId);
  if (error) redirect(`/${locale}/community/${postId}?error=action`);
  redirect(
    leaveTo ? leaveTo(locale) : `/${locale}/community/${postId}?done=${done}`,
  );
}

export async function toggleLike(form: FormData) {
  const on = form.get("on") === "1";
  await act(
    form,
    (s, id) => s.rpc("set_reaction", { p_post_id: id, p_on: on }),
    on ? "liked" : "unliked",
  );
}

export async function toggleFollow(form: FormData) {
  const on = form.get("on") === "1";
  await act(
    form,
    (s, id) => s.rpc("follow_author", { p_post_id: id, p_on: on }),
    on ? "followed" : "unfollowed",
  );
}

export async function addComment(form: FormData) {
  const body = String(form.get("body") ?? "")
    .trim()
    .slice(0, 1000);
  if (!body)
    redirect(
      `/${localeFrom(form)}/community/${String(form.get("post_id") ?? "")}`,
    );
  await act(
    form,
    (s, id) => s.rpc("add_comment", { p_post_id: id, p_body: body }),
    "commented",
  );
}

export async function deleteComment(form: FormData) {
  const commentId = String(form.get("comment_id") ?? "");
  await act(
    form,
    (s) =>
      s.rpc("delete_comment", { p_id: UUID.test(commentId) ? commentId : "" }),
    "deleted",
  );
}

export async function reportContent(form: FormData) {
  const kind = form.get("kind") === "comment" ? "comment" : "post";
  const target = String(form.get("target_id") ?? "");
  const reason = String(form.get("reason") ?? "");
  const note = String(form.get("note") ?? "")
    .trim()
    .slice(0, 500);
  await act(
    form,
    (s) =>
      s.rpc("report_content", {
        p_kind: kind,
        p_id: UUID.test(target) ? target : "",
        p_reason: REASONS.includes(reason) ? reason : "other",
        p_note: note || undefined,
      }),
    "reported",
  );
}

export async function blockAuthor(form: FormData) {
  const kind = form.get("kind") === "comment" ? "comment" : "post";
  const target = String(form.get("target_id") ?? "");
  await act(
    form,
    (s) =>
      s.rpc("block_author", {
        p_kind: kind,
        p_id: UUID.test(target) ? target : "",
      }),
    "blocked",
    (locale) => `/${locale}/community?blocked=1`,
  );
}
