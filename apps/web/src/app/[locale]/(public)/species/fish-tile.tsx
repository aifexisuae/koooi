/** Decorative colour tile until curated photos exist. */
export function FishTile({
  colour,
  size = "md",
}: {
  colour: string;
  size?: "md" | "lg";
}) {
  const box = size === "lg" ? "h-40 w-full" : "h-12 w-12 shrink-0";
  return (
    <div
      aria-hidden="true"
      className={`${box} flex items-center justify-center rounded-lg text-white`}
      style={{
        background: `linear-gradient(135deg, ${colour}, var(--k-secondary))`,
      }}
    >
      <span className={size === "lg" ? "text-6xl" : "text-xl"}>🐟</span>
    </div>
  );
}
