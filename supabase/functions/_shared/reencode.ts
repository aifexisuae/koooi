// Re-encodes an uploaded photo for public use: decodes the pixels and
// writes a fresh JPEG, so EXIF (GPS, device, time) and any other metadata
// never leave the private original. Large images are scaled down.
import { decode, Image } from "npm:imagescript@1.3.0";

export type Encoded = { bytes: Uint8Array; width: number; height: number };

export const MAX_EDGE = 1600;

export async function reencodeJpeg(input: Uint8Array, maxEdge = MAX_EDGE, quality = 80): Promise<Encoded> {
  const decoded = await decode(input, true);
  if (!(decoded instanceof Image)) throw new Error("unsupported_image");
  const scale = Math.min(1, maxEdge / Math.max(decoded.width, decoded.height));
  const img = scale < 1
    ? decoded.resize(Math.round(decoded.width * scale), Math.round(decoded.height * scale))
    : decoded;
  const bytes = await img.encodeJPEG(quality);
  return { bytes, width: img.width, height: img.height };
}
