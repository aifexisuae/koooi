"use client";

import { useState } from "react";

/**
 * Adds the rough area to a catch without a saved spot, so the server can
 * find its district. The position is rounded to 0.1 degree (about 11 km)
 * here in the browser: the exact one never leaves the device.
 */
export function AreaField({ label, help, failed }: { label: string; help: string; failed: string }) {
  const [area, setArea] = useState<{ lat: number; lng: number } | null>(null);
  const [state, setState] = useState<"off" | "reading" | "on" | "failed">("off");

  function toggle(on: boolean) {
    setArea(null);
    if (!on) return setState("off");
    if (!navigator.geolocation) return setState("failed");
    setState("reading");
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => {
        const round = (v: number) => Math.round(v * 10) / 10;
        setArea({ lat: round(coords.latitude), lng: round(coords.longitude) });
        setState("on");
      },
      () => setState("failed"),
      { maximumAge: 600_000, timeout: 15_000 },
    );
  }

  return (
    <div className="flex flex-col gap-1">
      <label className="flex items-center gap-3">
        <input
          type="checkbox"
          className="size-5"
          checked={state === "reading" || state === "on"}
          onChange={(e) => toggle(e.target.checked)}
          aria-describedby="area-help"
        />
        <span>{label}</span>
      </label>
      <p id="area-help" className="text-sm opacity-75">
        {help}
      </p>
      <p role="status" className="text-sm font-semibold">
        {state === "failed" ? failed : null}
      </p>
      {area && (
        <>
          <input type="hidden" name="area_lat" value={area.lat} />
          <input type="hidden" name="area_lng" value={area.lng} />
        </>
      )}
    </div>
  );
}
