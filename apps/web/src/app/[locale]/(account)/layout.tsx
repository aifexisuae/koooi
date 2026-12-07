import type { Metadata } from "next";

/** Sign-in and account pages are never indexed. */
export const metadata: Metadata = { robots: { index: false, follow: false } };

export default function AccountLayout({ children }: LayoutProps<"/[locale]">) {
  return (
    <main className="mx-auto flex w-full max-w-md flex-1 flex-col gap-6 p-6">
      {children}
    </main>
  );
}
