/**
 * The only pages the website serves, without the locale (owner, 2 Jan 2027:
 * no web access for users; anglers, shops and clubs use the phone app).
 * Everything else is closed by proxy.ts. The code of the closed pages stays
 * in the repository; to reopen one, allow its path here.
 */
const openPages = new Set([
  "legal/privacy",
  "legal/terms",
  "legal/community-rules",
  "legal/delete-account",
]);

/** True for an open page, given the path after the locale. */
export const isOpenPage = (path: string) => openPages.has(path);
