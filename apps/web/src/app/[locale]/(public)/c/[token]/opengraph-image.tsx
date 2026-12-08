import { ImageResponse } from "next/og";

import { isLocale } from "@/i18n/config";

import { loadSharedCatch } from "./shared";

export const alt = "Koooi";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

// The picture carries only language-neutral text (scientific name, numbers,
// date and the brand) because the image renderer cannot shape Malayalam,
// Hindi or Arabic. The localized card is on the page itself.
export default async function Image({
  params,
}: {
  params: Promise<{ locale: string; token: string }>;
}) {
  const { locale, token } = await params;
  const c = await loadSharedCatch(token, isLocale(locale) ? locale : "en");
  const facts = c
    ? [
        c.weight_g
          ? `${(c.weight_g / 1000).toFixed(c.weight_g % 1000 === 0 ? 0 : 2)} kg`
          : null,
        c.length_mm
          ? `${(c.length_mm / 10).toFixed(c.length_mm % 10 === 0 ? 0 : 1)} cm`
          : null,
        c.caught_on,
      ].filter(Boolean)
    : [];
  return new ImageResponse(
    <div
      style={{
        width: "100%",
        height: "100%",
        display: "flex",
        flexDirection: "column",
        justifyContent: "space-between",
        padding: 72,
        background: "linear-gradient(135deg, #0057B8 0%, #007C7C 100%)",
        color: "white",
      }}
    >
      <div
        style={{
          display: "flex",
          fontSize: 44,
          fontWeight: 700,
          color: "#FFC233",
        }}
      >
        Koooi
      </div>
      <div style={{ display: "flex", flexDirection: "column", gap: 24 }}>
        <div style={{ display: "flex", fontSize: 76, fontStyle: "italic" }}>
          {c?.scientific_name ?? "Koooi"}
        </div>
        <div style={{ display: "flex", gap: 40, fontSize: 48 }}>
          {facts.map((f) => (
            <div key={f} style={{ display: "flex" }}>
              {f}
            </div>
          ))}
        </div>
      </div>
      <div
        style={{
          display: "flex",
          height: 12,
          width: 240,
          background: "#FFC233",
          borderRadius: 6,
        }}
      />
    </div>,
    size,
  );
}
