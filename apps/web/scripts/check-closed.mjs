// Checks that the built website serves only the legal pages (owner, 2 Jan
// 2027: no web access for users). Requests every page and API route found in
// src/app, so a new page is covered without editing this file.
// Run after `npm run build`: node scripts/check-closed.mjs
import { spawn } from "node:child_process";
import { readdirSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));
const port = process.env.PORT ?? "3199";
const base = `http://127.0.0.1:${port}`;
const open = new Set([
  "/en/legal/privacy",
  "/en/legal/terms",
  "/en/legal/community-rules",
  "/en/legal/delete-account",
]);

const routes = readdirSync(`${root}/src/app`, { recursive: true })
  .map((f) => f.replaceAll("\\", "/"))
  .filter((f) => /(^|\/)(page\.tsx|route\.ts)$/.test(f))
  .map((f) => "/" + f
    .replace(/\/?(page\.tsx|route\.ts)$/, "")
    .replace(/\([^)]+\)\/?/g, "")
    .replace("[locale]", "en")
    .replace(/\[[^\]]+\]/g, "x")
    .replace(/\/$/, ""));

const failures = [];
const check = (ok, text) => { if (!ok) failures.push(text); };
const get = (path, init) => fetch(base + path, { redirect: "manual", ...init });
const marker = "data-closed";

const server = spawn(process.execPath, [
  fileURLToPath(import.meta.resolve("next/dist/bin/next")), "start", "-p", port,
], { cwd: root, stdio: "ignore" });
try {
  for (let i = 0; ; i++) {
    try { await get("/robots.txt"); break; } catch (e) {
      if (i > 60) throw e;
      await new Promise((r) => setTimeout(r, 250));
    }
  }

  check(routes.length > 30, `only ${routes.length} routes found`);
  for (const path of [...routes, "/en/spots/a.b", "/en/legal%2Fprivacy", "/en/LEGAL/terms", "/en/nothing"]) {
    const res = await get(path);
    const body = await res.text();
    if (open.has(path)) {
      check(res.status === 200 && !body.includes(marker), `${path} should be open, got ${res.status}`);
      const links = [...body.matchAll(/<a [^>]*href="(\/[^"#]*)/g)].map((m) => m[1]);
      for (const l of links) {
        check(/^\/(ml|en|hi|ar)(\/legal\/[a-z-]+)?$/.test(l), `${path} links to closed ${l}`);
      }
    } else if (path.startsWith("/api/") || path.includes(".")) {
      check(res.status === 404 && body === "", `${path} should be an empty 404, got ${res.status}`);
    } else {
      check(body.includes(marker), `${path} should show the closed notice, got ${res.status}`);
      // In-app navigation asks for the page as RSC data instead of HTML.
      const rsc = await get(path, { headers: { rsc: "1" }, redirect: "follow" });
      const type = rsc.headers.get("content-type") ?? "";
      check(type.includes("x-component") && (await rsc.text()).includes(marker), `${path} (RSC) got ${rsc.status} ${type}`);
    }
  }
  for (const path of open) {
    for (const l of ["ml", "hi", "ar"]) {
      const p = path.replace("/en/", `/${l}/`);
      check((await get(p)).status === 200, `${p} should be open`);
    }
    // Server actions of closed pages must not be reachable through open ones.
    const post = await get(path, { method: "POST", headers: { "next-action": "0".repeat(42) }, body: "[]" });
    check(post.status === 404, `POST ${path} got ${post.status}`);
  }
  for (const path of ["/sitemap.xml", "/firebase-messaging-sw.js"]) {
    check((await get(path)).status === 404, `${path} should be closed`);
  }
  const home = await get("/");
  check(home.status === 307 && home.headers.get("location")?.endsWith("/ml"), "/ should go to /ml");
} finally {
  server.kill();
}

if (failures.length) {
  console.error(failures.join("\n"));
  process.exit(1);
}
console.log(`Website closed to users: ${routes.length} routes checked, ${open.size} legal pages open`);
