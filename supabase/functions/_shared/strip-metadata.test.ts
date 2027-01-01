import assert from "node:assert/strict";
import { test } from "node:test";

import { imageType, type ImageType } from "./image-type.ts";
import { jpegOrientation } from "./orientation.ts";
import { stripMetadata } from "./strip-metadata.ts";

// Real 8x6 pictures, each with a GPS position (Dubai), the camera name
// "SecretPhone", a "SecretPlace" note and "turned" in EXIF. The JPEG is
// progressive and has "SecretVideo" after the picture, like a motion photo.
const bytes = (base64: string) => new Uint8Array(Buffer.from(base64, "base64"));
const photos: Record<ImageType, Uint8Array> = {
  "image/jpeg": bytes(
  "/9j/4AAQSkZJRgABAQAAAQABAAD/4QCsRXhpZgAATU0AKgAAAAgAAwEPAAIAAAAMAAAAMgESAAMAAAABAAYAAIglAAQAAAABAAAA" +
  "PgAAAABTZWNyZXRQaG9uZQAABAABAAIAAAACTgAAAAACAAUAAAADAAAAdAADAAIAAAACRQAAAAAEAAUAAAADAAAAjAAAAAAAAAAZ" +
  "AAAAAQAAAAwAAAABAAAAEgAAAAEAAAA3AAAAAQAAABAAAAABAAAADwAAAAH//gANU2VjcmV0UGxhY2X/2wBDABsSFBcUERsXFhce" +
  "HBsgKEIrKCUlKFE6PTBCYFVlZF9VXVtqeJmBanGQc1tdhbWGkJ6jq62rZ4C8ybqmx5moq6T/2wBDARweHigjKE4rK06kbl1upKSk" +
  "pKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKT/wgARCAAGAAgDASIAAhEBAxEB/8QAFQABAQAA" +
  "AAAAAAAAAAAAAAAAAAT/xAAUAQEAAAAAAAAAAAAAAAAAAAAD/9oADAMBAAIQAxAAAAGcMP8A/8QAFBABAAAAAAAAAAAAAAAAAAAA" +
  "AP/aAAgBAQABBQJ//8QAFBEBAAAAAAAAAAAAAAAAAAAAAP/aAAgBAwEBPwF//8QAFBEBAAAAAAAAAAAAAAAAAAAAAP/aAAgBAgEB" +
  "PwF//8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQAGPwJ//8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPyF//9oADAMB" +
  "AAIAAwAAABD7/8QAFBEBAAAAAAAAAAAAAAAAAAAAAP/aAAgBAwEBPxB//8QAFBEBAAAAAAAAAAAAAAAAAAAAAP/aAAgBAgEBPxB/" +
  "/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxB//9lTZWNyZXRWaWRlbw=="),
  "image/png": bytes(
  "iVBORw0KGgoAAAANSUhEUgAAAAgAAAAGCAIAAABxZ0isAAAAE3RFWHRDb21tZW50AFNlY3JldFBsYWNla3zWSgAAAKRlWElmTU0A" +
  "KgAAAAgAAwEPAAIAAAAMAAAAMgESAAMAAAABAAYAAIglAAQAAAABAAAAPgAAAABTZWNyZXRQaG9uZQAABAABAAIAAAACTgAAAAAC" +
  "AAUAAAADAAAAdAADAAIAAAACRQAAAAAEAAUAAAADAAAAjAAAAAAAAAAZAAAAAQAAAAwAAAABAAAAEgAAAAEAAAA3AAAAAQAAABAA" +
  "AAABAAAADwAAAAH+j2s9AAAAIElEQVR4nGP8xcUlFTCNAQMwikQtwBRlYGBgwipKXQkAsmYDJxiP2xYAAAAASUVORK5CYII="),
  "image/webp": bytes(
  "UklGRhYBAABXRUJQVlA4WAoAAAAMAAAABwAABQAAVlA4IDIAAADQAQCdASoIAAYAAUAmJbACdLoB+AADsAD+8ut//OJza20P+nP/" +
  "ypA6wqp0ajpTdFQAAEVYSUakAAAATU0AKgAAAAgAAwEPAAIAAAAMAAAAMgESAAMAAAABAAYAAIglAAQAAAABAAAAPgAAAABTZWNy" +
  "ZXRQaG9uZQAABAABAAIAAAACTgAAAAACAAUAAAADAAAAdAADAAIAAAACRQAAAAAEAAUAAAADAAAAjAAAAAAAAAAZAAAAAQAAAAwA" +
  "AAABAAAAEgAAAAEAAAA3AAAAAQAAABAAAAABAAAADwAAAAFYTVAgEgAAADx4PlNlY3JldFBsYWNlPC94Pg=="),
};
const text = (b: Uint8Array) => Buffer.from(b).toString("latin1");

for (const [type, photo] of Object.entries(photos) as [ImageType, Uint8Array][]) {
  test(`${type}: position, camera and notes are gone, the picture stays`, () => {
    assert.match(text(photo), /Secret/);
    const clean = stripMetadata(photo, type)!;
    assert.doesNotMatch(text(clean), /Secret|GPS|XMP|eXIf|tEXt/);
    assert.equal(imageType(clean), type);
    assert.ok(clean.length < photo.length);
    // Nothing is left to remove the second time.
    assert.deepEqual(stripMetadata(clean, type), clean);
  });

  test(`${type}: a cut-off file is refused`, () => {
    assert.equal(stripMetadata(photo.subarray(0, 40), type), null);
  });
}

test("a JPEG keeps which way up it is, and only that", () => {
  const clean = stripMetadata(photos["image/jpeg"], "image/jpeg")!;
  assert.equal(jpegOrientation(photos["image/jpeg"]), 6);
  assert.equal(jpegOrientation(clean), 6);
  // One EXIF segment of 36 bytes: no room for a position.
  assert.equal(text(clean).split("Exif").length, 2);
  assert.deepEqual([...clean.subarray(2, 6)], [0xff, 0xe1, 0x00, 0x22]);
});

test("the WebP header no longer promises EXIF or XMP, and its size is right", () => {
  const clean = stripMetadata(photos["image/webp"], "image/webp")!;
  const view = new DataView(clean.buffer, clean.byteOffset);
  assert.equal(view.getUint32(4, true), clean.length - 8);
  assert.equal(clean[20] & 0x0c, 0);
});

test("anything that is not a photo is refused", () => {
  const junk = new Uint8Array(64).fill(7);
  for (const type of Object.keys(photos) as ImageType[]) assert.equal(stripMetadata(junk, type), null);
});
