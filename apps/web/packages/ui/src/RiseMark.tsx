/** Rise app mark (provisional until the official logo artwork is exported). */
export function RiseMark({ size = 40 }: { size?: number }) {
  return (
    <span
      role="img"
      aria-label="Rise"
      className="inline-flex items-center justify-center bg-brand font-bold text-ink"
      style={{ width: size, height: size, borderRadius: size * 0.14, fontSize: size * 0.3 }}
    >
      Rise
    </span>
  );
}
