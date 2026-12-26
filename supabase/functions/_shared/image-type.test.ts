import { imageType, toBase64 } from "./image-type.ts";

function equal(actual: unknown, expected: unknown) {
  if (actual !== expected) throw new Error(`expected ${expected}, got ${actual}`);
}

Deno.test("reads the image type from the bytes", () => {
  equal(imageType(new Uint8Array([0xff, 0xd8, 0xff, 0xe0])), "image/jpeg");
  equal(imageType(new Uint8Array([0x89, 0x50, 0x4e, 0x47])), "image/png");
  equal(imageType(new TextEncoder().encode("RIFF1234WEBPVP8 ")), "image/webp");
  equal(imageType(new TextEncoder().encode("....ftypheic")), null);
  equal(imageType(new Uint8Array()), null);
});

Deno.test("base64 matches across chunk borders", () => {
  const bytes = new Uint8Array(0x8000 * 2 + 5).map((_, i) => i % 256);
  equal(toBase64(bytes), btoa(Array.from(bytes, (b) => String.fromCharCode(b)).join("")));
});
