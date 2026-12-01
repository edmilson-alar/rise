import { Slot } from "@radix-ui/react-slot";
import { cva, type VariantProps } from "class-variance-authority";
import { Loader2 } from "lucide-react";
import type { ButtonHTMLAttributes } from "react";

import { cn } from "./cn";

/** One primary (yellow) button per screen: the main action (visual-language §2, §5). */
export const buttonVariants = cva(
  "inline-flex items-center justify-center gap-2 whitespace-nowrap font-semibold transition-colors duration-[var(--rise-motion-fast)] disabled:pointer-events-none",
  {
    variants: {
      variant: {
        primary: "bg-brand text-on-brand hover:bg-brand-pressed disabled:bg-sunken disabled:text-faint",
        secondary: "border border-ink bg-page text-ink hover:bg-sunken disabled:border-line disabled:text-faint",
        ghost: "text-ink hover:bg-sunken disabled:text-faint",
        danger: "bg-danger text-white hover:brightness-95 disabled:bg-sunken disabled:text-faint",
        link: "px-0 text-ink underline underline-offset-4 hover:decoration-2 disabled:text-faint",
      },
      size: {
        md: "h-10 rounded-sm px-4 text-body",
        sm: "h-8 rounded-sm px-3 text-label",
        icon: "size-8 rounded-sm",
      },
    },
    compoundVariants: [{ variant: "link", className: "h-auto px-0" }],
    defaultVariants: { variant: "primary", size: "md" },
  },
);

type Props = ButtonHTMLAttributes<HTMLButtonElement> &
  VariantProps<typeof buttonVariants> & {
    /** Shows a spinner and `loadingText`; the button keeps its place and ignores clicks. */
    loading?: boolean;
    loadingText?: string;
    asChild?: boolean;
  };

export function Button({ variant, size, className, loading, loadingText, asChild, children, disabled, onClick, ...props }: Props) {
  const Comp = asChild ? Slot : "button";
  return (
    <Comp
      type={asChild ? undefined : "button"}
      className={cn(buttonVariants({ variant, size }), loading && "cursor-progress", className)}
      disabled={asChild ? undefined : disabled}
      aria-disabled={loading || disabled || undefined}
      aria-busy={loading || undefined}
      onClick={loading ? undefined : onClick}
      {...props}
    >
      {asChild ? (
        children
      ) : (
        <>
          {loading && <Loader2 aria-hidden className="size-4 animate-spin" />}
          {loading && loadingText ? loadingText : children}
        </>
      )}
    </Comp>
  );
}
