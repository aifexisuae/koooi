import type { CSSProperties, ReactNode } from "react";

export const colours = {
  primary: "#0057B8",
  surface: "#F2F7FD",
  line: "#C2CBDD",
  muted: "#3A4763",
  danger: "#C42B1C",
  ink: "#0F1B33",
};

export const input: CSSProperties = {
  minHeight: 44,
  padding: "8px 12px",
  borderRadius: 8,
  border: `1px solid ${colours.line}`,
  font: "inherit",
};

export const button: CSSProperties = {
  minHeight: 44,
  padding: "0 16px",
  borderRadius: 8,
  border: "none",
  background: colours.primary,
  color: "#fff",
  fontWeight: 600,
  font: "inherit",
  cursor: "pointer",
};

export function Narrow({ title, children }: { title: string; children: ReactNode }) {
  return (
    <main style={{ maxWidth: 420, margin: "48px auto", padding: 24, color: colours.ink }}>
      <p style={{ color: colours.muted, margin: 0 }}>Koooi Admin</p>
      <h1 style={{ marginTop: 4 }}>{title}</h1>
      <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>{children}</div>
    </main>
  );
}

export function Alert({ children }: { children: ReactNode }) {
  return (
    <p role="alert" style={{ color: colours.danger, fontWeight: 600, margin: 0 }}>
      {children}
    </p>
  );
}
