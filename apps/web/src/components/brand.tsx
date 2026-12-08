import type { ReactNode, SVGProps } from "react";

/**
 * Shared Koooi look for the web (polish pass, 8 Dec 2026): logo, icons,
 * hero wave and the welcome illustration. Mirrors apps/mobile/lib/ui/brand.dart.
 * Icons are small inline SVGs, so there is no icon dependency.
 */

type IconName =
  | "hook"
  | "user"
  | "book"
  | "palette"
  | "logout"
  | "pin"
  | "lock"
  | "chevron"
  | "check"
  | "moon"
  | "cloud"
  | "waves"
  | "alert"
  | "bell";

const paths: Record<IconName, ReactNode> = {
  bell: (
    <>
      <path d="M6 16V11a6 6 0 1 1 12 0v5l1.5 2h-15Z" />
      <path d="M10 20.5a2 2 0 0 0 4 0" />
    </>
  ),
  hook: (
    <>
      <path d="M2.5 12c3-4.2 8.2-5.2 12.3-2.7L19.5 6v12l-4.7-3.3C10.7 17.2 5.5 16.2 2.5 12Z" />
      <circle cx="8" cy="11" r="0.8" fill="currentColor" />
    </>
  ),
  user: (
    <>
      <circle cx="12" cy="8" r="4" />
      <path d="M4 20c1.5-3.5 4.5-5 8-5s6.5 1.5 8 5" />
    </>
  ),
  book: (
    <>
      <path d="M3 5.5C5.5 4 8.5 4 12 6c3.5-2 6.5-2 9-.5V19c-2.5-1.5-5.5-1.5-9 .5-3.5-2-6.5-2-9-.5Z" />
      <path d="M12 6v13.5" />
    </>
  ),
  palette: (
    <>
      <path d="M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.9 1.4-2l-.4-1a1.6 1.6 0 0 1 1.5-2.2H17a4 4 0 0 0 4-4C21 6.8 17 3 12 3Z" />
      <circle cx="7.5" cy="11" r="1" />
      <circle cx="10" cy="7.5" r="1" />
      <circle cx="14.5" cy="7.5" r="1" />
    </>
  ),
  logout: (
    <>
      <path d="M10 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h4" />
      <path d="m15 8 4 4-4 4M19 12H9" />
    </>
  ),
  pin: (
    <>
      <path d="M12 21s7-6.2 7-11.5a7 7 0 1 0-14 0C5 14.8 12 21 12 21Z" />
      <circle cx="12" cy="9.5" r="2.5" />
    </>
  ),
  lock: (
    <>
      <rect x="5" y="10" width="14" height="10" rx="2" />
      <path d="M8 10V7a4 4 0 0 1 8 0v3" />
    </>
  ),
  chevron: <path d="m9 6 6 6-6 6" />,
  check: <path d="m5 12.5 4.5 4.5L19 7.5" />,
  moon: <path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5Z" />,
  cloud: <path d="M7 18a4 4 0 0 1-.5-8A6 6 0 0 1 18 9.5a4.3 4.3 0 0 1-.5 8.5Z" />,
  waves: (
    <path d="M3 8c2-1.5 4-1.5 6 0s4 1.5 6 0 4-1.5 6 0M3 13c2-1.5 4-1.5 6 0s4 1.5 6 0 4-1.5 6 0M3 18c2-1.5 4-1.5 6 0s4 1.5 6 0 4-1.5 6 0" />
  ),
  alert: (
    <>
      <path d="M12 3 2 20h20Z" />
      <path d="M12 10v4M12 17h.01" />
    </>
  ),
};

export function Icon({
  name,
  className = "size-5",
  flip = false,
  ...rest
}: { name: IconName; flip?: boolean } & SVGProps<SVGSVGElement>) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={`${className} ${flip ? "rtl:-scale-x-100" : ""}`}
      {...rest}
    >
      {paths[name]}
    </svg>
  );
}

/** Yellow hook tile and the name. The name is the same in every language. */
export function Logo({ className = "" }: { className?: string }) {
  return (
    <span className={`inline-flex items-center gap-2 ${className}`}>
      <span className="grid size-9 place-items-center rounded-xl bg-accent text-foreground">
        <Icon name="hook" className="size-5" />
      </span>
      <span dir="ltr" className="text-2xl font-extrabold tracking-tight">
        Koooi
      </span>
    </span>
  );
}

/** Gentle wave along the bottom of a hero. */
export function HeroWave() {
  return (
    <svg
      aria-hidden="true"
      viewBox="0 0 400 40"
      preserveAspectRatio="none"
      className="pointer-events-none absolute inset-x-0 bottom-0 h-10 w-full opacity-15"
    >
      <path
        d="M0 22 Q25 6 50 22 T100 22 T150 22 T200 22 T250 22 T300 22 T350 22 T400 22 V40 H0Z"
        fill="#fff"
      />
    </svg>
  );
}

function Fish({ x, y, r, body, eye }: { x: number; y: number; r: number; body: string; eye: string }) {
  return (
    <g>
      <ellipse cx={x + r} cy={y + r * 0.6} rx={r} ry={r * 0.55} fill={body} />
      <path
        d={`M${x + r * 1.9} ${y + r * 0.6} L${x + r * 2.6} ${y + r * 0.12} L${x + r * 2.6} ${y + r * 1.08}Z`}
        fill={body}
      />
      <circle cx={x + r * 0.5} cy={y + r * 0.48} r={r * 0.12} fill={eye} />
    </g>
  );
}

/** Welcome scene: sun, boat, line and fish over layered waves. */
export function WelcomeScene({ className = "" }: { className?: string }) {
  return (
    <svg
      aria-hidden="true"
      viewBox="0 0 340 230"
      className={`rounded-hero bg-white/5 ${className}`}
    >
      <circle cx="250" cy="66" r="54" fill="#fff" opacity="0.1" />
      <circle cx="250" cy="66" r="36" fill="var(--k-accent)" />
      <path
        d="M0 146 Q22 132 45 146 T90 146 T135 146 T180 146 T225 146 T270 146 T315 146 T360 146 V230 H0Z"
        fill="var(--k-color-aqua-500)"
        opacity="0.35"
      />
      <path d="M58 144 H148 L138 158 H70Z" fill="#fff" />
      <rect x="102" y="106" width="3" height="38" fill="#fff" />
      <path d="M105 106 V136 H130Z" fill="var(--k-color-sun-200)" />
      <path
        d="M0 170 Q22 156 45 170 T90 170 T135 170 T180 170 T225 170 T270 170 T315 170 T360 170 V230 H0Z"
        fill="var(--k-color-blue-500)"
        opacity="0.6"
      />
      <path d="M138 146 Q198 60 268 118" stroke="#fff" strokeWidth="2" fill="none" opacity="0.9" />
      <path d="M268 120 V196" stroke="#fff" strokeWidth="1.5" strokeDasharray="4 4" opacity="0.8" />
      <Fish x={236} y={196} r={26} body="var(--k-accent)" eye="var(--k-color-blue-900)" />
      <Fish x={40} y={208} r={14} body="var(--k-color-aqua-100)" eye="var(--k-color-blue-700)" />
    </svg>
  );
}

/** Rounded square with an icon on a light tint. */
export function IconTile({
  name,
  tone,
}: {
  name: IconName;
  tone: "blue" | "aqua" | "sun" | "leaf" | "coral" | "slate";
}) {
  const tones = {
    blue: "bg-blue-100 text-blue-700",
    aqua: "bg-aqua-100 text-aqua-700",
    sun: "bg-sun-100 text-warning",
    leaf: "bg-leaf-100 text-success",
    coral: "bg-coral-100 text-danger",
    slate: "bg-neutral-100 text-muted",
  } as const;
  return (
    <span className={`grid size-10 shrink-0 place-items-center rounded-xl ${tones[tone]}`}>
      <Icon name={name} />
    </span>
  );
}

/** Sign-in pages: welcome panel beside the form card (stacked on phones). */
export function AuthFrame({
  headline,
  tagline,
  children,
}: {
  headline: string;
  tagline: string;
  children: ReactNode;
}) {
  return (
    <div className="grid items-stretch gap-6 md:grid-cols-2">
      <section className="on-primary hero-gradient relative flex flex-col justify-center overflow-hidden rounded-hero p-6 pb-12 text-on-primary md:p-10">
        <WelcomeScene className="mx-auto w-full max-w-xs md:max-w-sm" />
        <p className="mt-6 text-3xl font-extrabold leading-tight tracking-tight">
          {headline}
        </p>
        <p className="mt-2 text-white/85">{tagline}</p>
        <HeroWave />
      </section>
      <div className="flex flex-col justify-center gap-4 rounded-card bg-white p-6 shadow-soft md:p-10">
        {children}
      </div>
    </div>
  );
}
