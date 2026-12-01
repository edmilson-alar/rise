import * as LabelPrimitive from "@radix-ui/react-label";
import { AlertCircle, Eye, EyeOff } from "lucide-react";
import {
  type ComponentProps,
  type ReactNode,
  type Ref,
  cloneElement,
  isValidElement,
  useId,
  useRef,
  useState,
} from "react";

import { cn } from "./cn";

export function Label({ className, ...props }: ComponentProps<typeof LabelPrimitive.Root>) {
  return <LabelPrimitive.Root className={cn("text-label font-semibold text-ink", className)} {...props} />;
}

const fieldBase =
  "w-full rounded-sm border border-line bg-page px-3 text-body text-ink placeholder:text-faint transition-colors " +
  "focus:border-ink focus:outline-2 focus:outline-ink focus:-outline-offset-1 disabled:bg-sunken disabled:text-faint " +
  "aria-[invalid=true]:border-danger aria-[invalid=true]:outline-danger";

export function Input({ className, ref, ...props }: ComponentProps<"input"> & { ref?: Ref<HTMLInputElement> }) {
  return <input ref={ref} className={cn(fieldBase, "h-10", className)} {...props} />;
}

export function Textarea({ className, ...props }: ComponentProps<"textarea">) {
  return <textarea className={cn(fieldBase, "min-h-20 py-2", className)} {...props} />;
}

/** The error line under a field: what is wrong and how to fix it. */
export function FieldError({ id, children }: { id?: string; children: ReactNode }) {
  return (
    <p id={id} role="alert" className="flex items-start gap-1.5 text-label font-semibold text-danger">
      <AlertCircle aria-hidden className="mt-0.5 size-4 shrink-0" />
      <span>{children}</span>
    </p>
  );
}

/**
 * Label above, control, then the error or the hint under it (never placeholder-only).
 * The child control gets its id, aria-invalid and aria-describedby.
 */
export function Field({
  label,
  hint,
  error,
  optionalText,
  children,
  className,
}: {
  label: string;
  hint?: ReactNode;
  error?: string | null;
  optionalText?: string;
  children: ReactNode;
  className?: string;
}) {
  const id = useId();
  const describedBy = `${id}-desc`;
  const control = isValidElement<Record<string, unknown>>(children)
    ? cloneElement(children, {
        id,
        "aria-invalid": error ? true : undefined,
        "aria-describedby": error || hint ? describedBy : undefined,
      })
    : children;
  return (
    <div className={cn("flex flex-col gap-2", className)}>
      <Label htmlFor={id}>
        {label}
        {optionalText && <span className="ml-1 font-normal text-muted">({optionalText})</span>}
      </Label>
      {control}
      {error ? (
        <FieldError id={describedBy}>{error}</FieldError>
      ) : hint ? (
        <p id={describedBy} className="text-label text-muted">
          {hint}
        </p>
      ) : null}
    </div>
  );
}

export function PasswordInput({
  showLabel,
  hideLabel,
  className,
  ...props
}: ComponentProps<"input"> & { showLabel: string; hideLabel: string }) {
  const [shown, setShown] = useState(false);
  return (
    <div className="relative">
      <Input {...props} type={shown ? "text" : "password"} className={cn("pr-11", className)} />
      <button
        type="button"
        onClick={() => setShown((v) => !v)}
        aria-label={shown ? hideLabel : showLabel}
        aria-pressed={shown}
        className="absolute inset-y-0 right-0 flex w-10 items-center justify-center text-muted hover:text-ink"
      >
        {shown ? <EyeOff aria-hidden className="size-4" /> : <Eye aria-hidden className="size-4" />}
      </button>
    </div>
  );
}

/** Digits only, at most 9, grouped as `84 123 4567`. A pasted +258 is removed. */
export function groupMozPhone(text: string): string {
  let digits = text.replace(/\D/g, "");
  if (digits.length > 9 && digits.startsWith("258")) digits = digits.slice(3);
  digits = digits.slice(0, 9);
  return [digits.slice(0, 2), digits.slice(2, 5), digits.slice(5)].filter(Boolean).join(" ");
}

/** Phone input with the fixed +258 prefix. `value` is the grouped text. */
export function PhoneInput({
  value,
  onValueChange,
  className,
  ...props
}: Omit<ComponentProps<"input">, "value" | "onChange"> & { value: string; onValueChange: (v: string) => void }) {
  return (
    <div
      className={cn(
        "flex h-10 items-center rounded-sm border border-line bg-page focus-within:border-ink focus-within:outline-2 focus-within:outline-ink focus-within:-outline-offset-1",
        props["aria-invalid"] && "border-danger focus-within:outline-danger",
        className,
      )}
    >
      <span aria-hidden className="flex h-full items-center border-r border-line px-3 text-body text-muted">
        +258
      </span>
      <input
        {...props}
        type="tel"
        inputMode="numeric"
        autoComplete="tel-national"
        value={value}
        onChange={(e) => onValueChange(groupMozPhone(e.target.value))}
        className="tabular h-full min-w-0 flex-1 bg-transparent px-3 text-body text-ink outline-none"
      />
    </div>
  );
}

/**
 * One box per digit over a single input, so paste and autofill fill every box.
 * Calls `onComplete` when all digits are in.
 */
export function CodeInput({
  length,
  value,
  onChange,
  onComplete,
  label,
  disabled,
  invalid,
  autoFocus = true,
}: {
  length: number;
  value: string;
  onChange: (v: string) => void;
  onComplete?: (v: string) => void;
  label: string;
  disabled?: boolean;
  invalid?: boolean;
  autoFocus?: boolean;
}) {
  const ref = useRef<HTMLInputElement>(null);
  const [focused, setFocused] = useState(false);
  return (
    <div className="relative inline-flex gap-2" onClick={() => ref.current?.focus()}>
      {Array.from({ length }, (_, i) => {
        const active = focused && !disabled && i === Math.min(value.length, length - 1);
        return (
          <div
            key={i}
            aria-hidden
            className={cn(
              "tabular flex h-14 w-12 items-center justify-center rounded-sm border bg-page text-title font-semibold text-ink",
              invalid ? "border-2 border-danger" : active ? "border-2 border-ink" : "border-line",
              disabled && "bg-sunken text-faint",
            )}
          >
            {value[i] ?? ""}
          </div>
        );
      })}
      <input
        ref={ref}
        aria-label={label}
        aria-invalid={invalid || undefined}
        inputMode="numeric"
        autoComplete="one-time-code"
        autoFocus={autoFocus}
        disabled={disabled}
        value={value}
        maxLength={length + 12}
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        onChange={(e) => {
          const digits = e.target.value.replace(/\D/g, "").slice(0, length);
          onChange(digits);
          if (digits.length === length) onComplete?.(digits);
        }}
        className="absolute inset-0 cursor-default opacity-0"
      />
    </div>
  );
}

/** Two or three equal options; the chosen one is ink (never yellow: one accent per screen). */
export function Segmented<T extends string>({
  options,
  value,
  onChange,
  label,
}: {
  options: { value: T; label: string }[];
  value: T;
  onChange: (v: T) => void;
  label: string;
}) {
  return (
    <div role="radiogroup" aria-label={label} className="inline-flex rounded-sm border border-line p-0.5">
      {options.map((o) => (
        <button
          key={o.value}
          type="button"
          role="radio"
          aria-checked={o.value === value}
          onClick={() => onChange(o.value)}
          className={cn(
            "h-8 min-w-24 rounded-[6px] px-4 text-label font-semibold",
            o.value === value ? "bg-ink text-white" : "text-ink hover:bg-sunken",
          )}
        >
          {o.label}
        </button>
      ))}
    </div>
  );
}
