import Link from "next/link";

import type { Locale } from "@/i18n/config";
import { tx, type Spot } from "@/prototype/data";

/** Rough outline of Kerala for the prototype map only (not survey data). */
const outline: [number, number][] = [
  [12.8, 74.86], [12.45, 74.98], [12.1, 75.15], [11.85, 75.35],
  [11.5, 75.62], [11.25, 75.77], [10.95, 75.88], [10.6, 76.0],
  [10.3, 76.13], [10.0, 76.22], [9.7, 76.29], [9.4, 76.36],
  [9.1, 76.44], [8.85, 76.58], [8.6, 76.8], [8.35, 77.0],
  [8.18, 77.18], [8.45, 77.28], [8.8, 77.2], [9.3, 77.25],
  [9.65, 77.2], [10.0, 77.25], [10.3, 77.2], [10.6, 76.85],
  [10.8, 76.8], [11.2, 76.8], [11.5, 76.4], [11.75, 76.05],
  [12.0, 75.9], [12.3, 75.6], [12.8, 75.2],
];
const south = 8.0, north = 13.0, west = 74.6, east = 77.6;
const width = 300;
const height = Math.round((width * (north - south)) / ((east - west) * 0.985));
const x = (lng: number) => ((lng - west) / (east - west)) * width;
const y = (lat: number) => ((north - lat) / (north - south)) * height;

/**
 * Prototype map: never mirrored for right-to-left languages (doc 04 §3).
 * Pins link to place pages. Phase 3 swaps in real map tiles.
 */
export function KeralaMap({
  spots,
  locale,
  label,
}: {
  spots: Spot[];
  locale: Locale;
  label: string;
}) {
  return (
    <div dir="ltr" className="mx-auto w-full max-w-xs">
      <svg
        viewBox={`0 0 ${width} ${height}`}
        role="img"
        aria-label={label}
        className="h-auto w-full rounded-card bg-aqua-100"
      >
        <polygon
          points={outline.map(([la, ln]) => `${x(ln)},${y(la)}`).join(" ")}
          fill="var(--k-color-leaf-100)"
          stroke="var(--k-color-blue-500)"
          strokeWidth="1.5"
        />
        {spots.map((s) => (
          <Link key={s.id} href={`/${locale}/spots/${s.id}`}>
            <title>{tx(locale, s.name)}</title>
            <circle cx={x(s.lng)} cy={y(s.lat)} r="12" fill="transparent" />
            <circle
              cx={x(s.lng)}
              cy={y(s.lat)}
              r="6"
              fill="var(--k-primary)"
              stroke="white"
              strokeWidth="2"
            />
          </Link>
        ))}
      </svg>
    </div>
  );
}
