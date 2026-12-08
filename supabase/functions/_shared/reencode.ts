// Re-encodes an uploaded photo for public use: decodes the pixels and
// writes a fresh JPEG, so EXIF (GPS, device, time) and any other metadata
// never leave the private original. Large images are scaled down. The
// EXIF orientation is applied to the pixels first, so phone photos stay
// upright once the tag is gone.
import { decode, Image } from "npm:imagescript@1.3.0";

import { jpegOrientation, orientationSteps } from "./orientation.ts";

export type Encoded = { bytes: Uint8Array; width: number; height: number };

export const MAX_EDGE = 1600;

export async function reencodeJpeg(input: Uint8Array, maxEdge = MAX_EDGE, quality = 80): Promise<Encoded> {
  const decoded = await decode(input, true);
  if (!(decoded instanceof Image)) throw new Error("unsupported_image");
  // imagescript: rotate(deg) turns clockwise; flip("horizontal") mirrors left-right.
  const steps = orientationSteps(jpegOrientation(input));
  let upright: Image = decoded;
  if (steps.rotate) upright = upright.rotate(steps.rotate);
  if (steps.mirror) upright = upright.flip("horizontal");
  const scale = Math.min(1, maxEdge / Math.max(upright.width, upright.height));
  const img = scale < 1
    ? upright.resize(Math.round(upright.width * scale), Math.round(upright.height * scale))
    : upright;
  const bytes = await img.encodeJPEG(quality);
  return { bytes, width: img.width, height: img.height };
}
