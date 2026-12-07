import type { Metadata } from "next";

/** Merchant and organiser portals are never indexed. */
export const metadata: Metadata = { robots: { index: false, follow: false } };

export default function PortalsLayout({ children }: LayoutProps<"/[locale]">) {
  return <div className="flex flex-1 flex-col">{children}</div>;
}
