import type { ButtonHTMLAttributes } from "react";

type Props = ButtonHTMLAttributes<HTMLButtonElement> & { variant?: "primary" | "secondary" };

/** Primary action uses the Rise yellow with dark text (contrast about 9:1). */
export function Button({ variant = "primary", className = "", ...props }: Props) {
  const look =
    variant === "primary"
      ? "bg-brand text-on-brand hover:brightness-95"
      : "bg-card text-ink border border-line hover:bg-surface";
  return (
    <button
      type="button"
      className={`inline-flex min-h-11 items-center justify-center rounded-md px-4 font-semibold disabled:opacity-50 ${look} ${className}`}
      {...props}
    />
  );
}
