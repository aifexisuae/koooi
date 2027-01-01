// Removes everything that is not the picture (GPS position, time, device,
// captions, thumbnails, embedded video) from a photo before it leaves our
// server for an AI provider. Works on the file's own structure, so the
// pixels are untouched and nothing is decoded. Each format keeps an allow
// list: a block we don't know is dropped, not passed on.
//
// The one piece of EXIF kept is which way up a JPEG is, rewritten on its
// own, because phones often store the pixels sideways.
import { type ImageType } from "./image-type.ts";
import { jpegOrientation } from "./orientation.ts";

/** The photo without metadata, or null when the file can't be read safely. */
export function stripMetadata(b: Uint8Array, type: ImageType): Uint8Array | null {
  switch (type) {
    case "image/jpeg": return stripJpeg(b);
    case "image/png": return stripPng(b);
    case "image/webp": return stripWebp(b);
  }
}

function join(parts: Uint8Array[]): Uint8Array {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let at = 0;
  for (const p of parts) {
    out.set(p, at);
    at += p.length;
  }
  return out;
}

function startsWith(b: Uint8Array, at: number, text: string): boolean {
  for (let i = 0; i < text.length; i++) if (b[at + i] !== text.charCodeAt(i)) return false;
  return true;
}

/** An EXIF segment that holds the orientation and nothing else. */
function orientationSegment(orientation: number): Uint8Array {
  return Uint8Array.from([
    0xff, 0xe1, 0x00, 0x22, // APP1, 34 bytes
    0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif"
    0x4d, 0x4d, 0x00, 0x2a, 0x00, 0x00, 0x00, 0x08, // big-endian TIFF
    0x00, 0x01, // one tag
    0x01, 0x12, 0x00, 0x03, 0x00, 0x00, 0x00, 0x01, 0x00, orientation, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, // no further tags
  ]);
}

function keepJpegSegment(b: Uint8Array, at: number, marker: number): boolean {
  const body = at + 4;
  if (marker === 0xe2) return startsWith(b, body, "ICC_PROFILE\0"); // colours
  if (marker === 0xee) return startsWith(b, body, "Adobe"); // colour transform
  if (marker >= 0xe0 && marker <= 0xef) return false; // EXIF, XMP, maker data
  if (marker === 0xfe) return false; // comment
  // Tables, frame and scan headers: the picture itself.
  return marker >= 0xc0 && marker <= 0xdf;
}

function stripJpeg(b: Uint8Array): Uint8Array | null {
  if (b.length < 4 || b[0] !== 0xff || b[1] !== 0xd8) return null;
  const parts = [b.subarray(0, 2)];
  const orientation = jpegOrientation(b);
  if (orientation !== 1) parts.push(orientationSegment(orientation));
  let i = 2;
  let sawScan = false;
  while (i < b.length) {
    if (b[i] !== 0xff) return null;
    while (i + 1 < b.length && b[i + 1] === 0xff) i++; // fill bytes
    if (i + 1 >= b.length) break;
    const marker = b[i + 1];
    // End of the picture. Phones append videos and depth maps after it.
    if (marker === 0xd9) break;
    if (i + 4 > b.length) return null;
    const end = i + 2 + ((b[i + 2] << 8) | b[i + 3]);
    if (end < i + 4 || end > b.length) return null;
    if (keepJpegSegment(b, i, marker)) parts.push(b.subarray(i, end));
    i = end;
    if (marker !== 0xda) continue;
    // Scan data runs to the next marker that is not stuffing or a restart.
    sawScan = true;
    const start = i;
    while (i < b.length) {
      if (b[i] === 0xff && i + 1 < b.length) {
        const m = b[i + 1];
        if (m !== 0x00 && m !== 0xff && !(m >= 0xd0 && m <= 0xd7)) break;
      }
      i++;
    }
    parts.push(b.subarray(start, i));
  }
  if (!sawScan) return null;
  parts.push(Uint8Array.from([0xff, 0xd9]));
  return join(parts);
}

const PNG_KEEP = new Set(["IHDR", "PLTE", "IDAT", "IEND", "tRNS", "gAMA", "cHRM", "sRGB", "iCCP", "sBIT"]);

function stripPng(b: Uint8Array): Uint8Array | null {
  const view = new DataView(b.buffer, b.byteOffset, b.byteLength);
  const parts = [b.subarray(0, 8)];
  let i = 8;
  while (i + 12 <= b.length) {
    const end = i + 12 + view.getUint32(i);
    if (end > b.length) return null;
    const name = String.fromCharCode(...b.subarray(i + 4, i + 8));
    if (PNG_KEEP.has(name)) parts.push(b.subarray(i, end));
    if (name === "IEND") return join(parts);
    i = end;
  }
  return null;
}

// Animations are refused: their frames can carry blocks of their own.
const WEBP_KEEP = new Set(["VP8 ", "VP8L", "VP8X", "ALPH", "ICCP"]);

function stripWebp(b: Uint8Array): Uint8Array | null {
  if (b.length < 20) return null;
  const view = new DataView(b.buffer, b.byteOffset, b.byteLength);
  const end = Math.min(b.length, 8 + view.getUint32(4, true));
  const parts = [b.slice(0, 12)];
  let image = false;
  let i = 12;
  while (i + 8 <= end) {
    const size = view.getUint32(i + 4, true);
    const next = i + 8 + size + (size % 2);
    if (i + 8 + size > end) return null;
    const name = String.fromCharCode(...b.subarray(i, i + 4));
    if (WEBP_KEEP.has(name)) {
      const chunk = b.slice(i, Math.min(next, end));
      if (name === "VP8X") chunk[8] &= ~0x0c; // no EXIF or XMP follows
      if (name === "VP8 " || name === "VP8L") image = true;
      parts.push(chunk);
    }
    i = next;
  }
  if (!image) return null;
  const out = join(parts);
  new DataView(out.buffer).setUint32(4, out.length - 8, true);
  return out;
}
