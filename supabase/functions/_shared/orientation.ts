// EXIF orientation (tag 0x0112) of a JPEG, read without a library. Phone
// cameras often store pixels sideways and set this tag; re-encoding drops
// the tag, so the pixels must be turned first. Returns 1 (normal) when the
// file has no readable tag.
export function jpegOrientation(b: Uint8Array): number {
  if (b.length < 4 || b[0] !== 0xff || b[1] !== 0xd8) return 1;
  let i = 2;
  while (i + 4 <= b.length) {
    if (b[i] !== 0xff) return 1;
    const marker = b[i + 1];
    if (marker === 0xda || marker === 0xd9) return 1; // image data starts: no EXIF before it
    const len = (b[i + 2] << 8) | b[i + 3];
    if (len < 2) return 1;
    if (
      marker === 0xe1 && i + 10 <= b.length &&
      b[i + 4] === 0x45 && b[i + 5] === 0x78 && b[i + 6] === 0x69 && b[i + 7] === 0x66 && b[i + 8] === 0 && b[i + 9] === 0
    ) {
      return tiffOrientation(b, i + 10, Math.min(b.length, i + 2 + len));
    }
    i += 2 + len;
  }
  return 1;
}

function tiffOrientation(b: Uint8Array, start: number, end: number): number {
  if (start + 8 > end) return 1;
  const little = b[start] === 0x49 && b[start + 1] === 0x49;
  const big = b[start] === 0x4d && b[start + 1] === 0x4d;
  if (!little && !big) return 1;
  const u16 = (o: number) => (little ? b[o] | (b[o + 1] << 8) : (b[o] << 8) | b[o + 1]);
  const u32 = (o: number) =>
    little
      ? (b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24)) >>> 0
      : ((b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3]) >>> 0;
  const ifd = start + u32(start + 4);
  if (ifd + 2 > end) return 1;
  const count = u16(ifd);
  for (let k = 0; k < count; k++) {
    const e = ifd + 2 + k * 12;
    if (e + 12 > end) return 1;
    if (u16(e) === 0x0112) {
      const v = u16(e + 8);
      return v >= 1 && v <= 8 ? v : 1;
    }
  }
  return 1;
}

/** The turns that make stored pixels upright: clockwise degrees, then an optional mirror. */
export function orientationSteps(o: number): { rotate: 0 | 90 | 180 | 270; mirror: boolean } {
  switch (o) {
    case 2: return { rotate: 0, mirror: true };
    case 3: return { rotate: 180, mirror: false };
    case 4: return { rotate: 180, mirror: true };
    case 5: return { rotate: 90, mirror: true };
    case 6: return { rotate: 90, mirror: false };
    case 7: return { rotate: 270, mirror: true };
    case 8: return { rotate: 270, mirror: false };
    default: return { rotate: 0, mirror: false };
  }
}
