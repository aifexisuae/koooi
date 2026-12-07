"use client";

import { useSyncExternalStore } from "react";

const subscribe = () => () => {};

/**
 * Sends the browser's UTC offset with the form so the catch time typed in a
 * datetime-local field is stored correctly. Without JavaScript the server
 * falls back to the region's offset.
 */
export function TimezoneField({ fallback }: { fallback: number }) {
  const offset = useSyncExternalStore(
    subscribe,
    () => new Date().getTimezoneOffset(),
    () => fallback,
  );
  return <input type="hidden" name="tz_offset" value={offset} />;
}
