import assert from "node:assert/strict";
import { test } from "node:test";

import { imageType, toBase64 } from "./image-type.ts";

test("reads the image type from the bytes", () => {
  assert.equal(imageType(new Uint8Array([0xff, 0xd8, 0xff, 0xe0])), "image/jpeg");
  assert.equal(imageType(new Uint8Array([0x89, 0x50, 0x4e, 0x47])), "image/png");
  assert.equal(imageType(new TextEncoder().encode("RIFF1234WEBPVP8 ")), "image/webp");
  assert.equal(imageType(new TextEncoder().encode("....ftypheic")), null);
  assert.equal(imageType(new Uint8Array()), null);
});

test("base64 matches across chunk borders", () => {
  const bytes = new Uint8Array(0x8000 * 2 + 5).map((_, i) => i % 256);
  assert.equal(toBase64(bytes), Buffer.from(bytes).toString("base64"));
});
