// Fails if any locale's message file is missing keys present in en.json,
// or has extra keys. Run as part of `npm run lint`.
import { readFileSync } from "node:fs";

const dir = new URL("../src/i18n/messages/", import.meta.url);
const flatten = (obj, prefix = "") =>
  Object.entries(obj).flatMap(([k, v]) =>
    v && typeof v === "object" ? flatten(v, `${prefix}${k}.`) : [`${prefix}${k}`],
  );
const keys = (locale) =>
  new Set(flatten(JSON.parse(readFileSync(new URL(`${locale}.json`, dir), "utf8"))));

const reference = keys("en");
let failed = false;
for (const locale of ["ml", "hi", "ar"]) {
  const other = keys(locale);
  const missing = [...reference].filter((k) => !other.has(k));
  const extra = [...other].filter((k) => !reference.has(k));
  if (missing.length || extra.length) {
    failed = true;
    console.error(`${locale}.json: missing [${missing.join(", ")}] extra [${extra.join(", ")}]`);
  }
}
if (failed) process.exit(1);
console.log("Message files in sync: en, ml, hi, ar");
