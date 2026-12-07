// Generates web CSS variables and Flutter Dart constants from
// design/tokens/tokens.json, and checks text contrast (WCAG AA 4.5:1).
// Usage: node scripts/build-tokens.mjs [--check]
import { readFileSync, writeFileSync } from "node:fs";

const root = new URL("../", import.meta.url);
const tokens = JSON.parse(readFileSync(new URL("design/tokens/tokens.json", root), "utf8"));
const check = process.argv.includes("--check");
const header = "Generated from design/tokens/tokens.json by scripts/build-tokens.mjs. Do not edit.";

const color = (name) => tokens.color[name] ?? tokens.color[tokens.semantic[name]];
const camel = (s) => s.replace(/-([a-z0-9])/g, (_, c) => c.toUpperCase());
const dartId = (prefix, key) => camel(`${prefix}-${key}`);

// Contrast check (WCAG 2.x relative luminance).
const lum = (hex) => {
  const [r, g, b] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255)
    .map((c) => (c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
};
const ratio = (a, b) => {
  const [x, y] = [lum(a), lum(b)].sort((m, n) => n - m);
  return (x + 0.05) / (y + 0.05);
};
const pairs = [
  ["text", "background"], ["text", "surface"], ["text-muted", "background"],
  ["text-muted", "surface"], ["on-primary", "primary"], ["primary", "background"],
  ["secondary", "background"], ["success", "background"], ["warning", "background"],
  ["danger", "background"], ["info", "background"],
];
let failed = false;
for (const [fg, bg] of pairs) {
  const r = ratio(color(fg), color(bg));
  if (r < 4.5) { failed = true; console.error(`Contrast ${fg} on ${bg} is ${r.toFixed(2)} (< 4.5)`); }
}

const css = [`/* ${header} */`, ":root {"];
for (const [k, v] of Object.entries(tokens.color)) css.push(`  --k-color-${k}: ${v};`);
for (const [k, v] of Object.entries(tokens.semantic)) css.push(`  --k-${k}: var(--k-color-${v});`);
for (const [k, v] of Object.entries(tokens.space)) css.push(`  --k-space-${k}: ${v / 16}rem;`);
for (const [k, v] of Object.entries(tokens.radius)) css.push(`  --k-radius-${k}: ${v}px;`);
for (const [k, v] of Object.entries(tokens["font-size"])) css.push(`  --k-font-size-${k}: ${v / 16}rem;`);
for (const [k, v] of Object.entries(tokens["line-height"])) css.push(`  --k-line-height-${k}: ${v};`);
css.push(`  --k-touch-target-min: ${tokens["touch-target"].min}px;`);
for (const [k, v] of Object.entries(tokens.motion)) css.push(`  --k-motion-${k}: ${v}ms;`);
css.push("}", "");

const dart = [`// ${header}`, "// ignore_for_file: constant_identifier_names", "",
  "import 'dart:ui' show Color;", "", "abstract final class KoooiTokens {"];
for (const [k, v] of Object.entries(tokens.color)) dart.push(`  static const ${dartId("color", k)} = Color(0xFF${v.slice(1).toUpperCase()});`);
for (const [k, v] of Object.entries(tokens.semantic)) dart.push(`  static const ${camel(k)} = ${dartId("color", v)};`);
for (const [k, v] of Object.entries(tokens.space)) dart.push(`  static const double ${dartId("space", k)} = ${v};`);
for (const [k, v] of Object.entries(tokens.radius)) dart.push(`  static const double ${dartId("radius", k)} = ${v};`);
for (const [k, v] of Object.entries(tokens["font-size"])) dart.push(`  static const double ${dartId("fontSize", k.replace(/^(\d)/, "x$1"))} = ${v};`);
for (const [k, v] of Object.entries(tokens["line-height"])) dart.push(`  static const double ${dartId("lineHeight", k)} = ${v};`);
dart.push(`  static const double touchTargetMin = ${tokens["touch-target"].min};`);
for (const [k, v] of Object.entries(tokens.motion)) dart.push(`  static const ${dartId("motion", k)} = Duration(milliseconds: ${v});`);
dart.push("}", "");

const outputs = {
  "apps/web/src/styles/tokens.css": css.join("\n"),
  "apps/mobile/lib/design/tokens.g.dart": dart.join("\n"),
};
for (const [path, content] of Object.entries(outputs)) {
  const url = new URL(path, root);
  if (check) {
    let current = "";
    try { current = readFileSync(url, "utf8"); } catch {}
    if (current !== content) { failed = true; console.error(`${path} is out of date: run node scripts/build-tokens.mjs`); }
  } else {
    writeFileSync(url, content);
  }
}
if (failed) process.exit(1);
console.log(check ? "Tokens up to date; contrast OK" : "Tokens written; contrast OK");
