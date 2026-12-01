import { AlertCircle, CheckCircle2, Clock, Info, WifiOff } from "lucide-react";
import type { ReactNode } from "react";

import { Button } from "./Button";
import { cn } from "./cn";

export type Tone = "info" | "success" | "warning" | "danger" | "offline";

const toneLook: Record<Tone, { rule: string; soft: string; text: string; Icon: typeof Info }> = {
  info: { rule: "border-info", soft: "bg-info-soft", text: "text-info", Icon: Info },
  success: { rule: "border-success", soft: "bg-success-soft", text: "text-success", Icon: CheckCircle2 },
  warning: { rule: "border-warning", soft: "bg-warning-soft", text: "text-warning", Icon: Clock },
  danger: { rule: "border-danger", soft: "bg-danger-soft", text: "text-danger", Icon: AlertCircle },
  offline: { rule: "border-warning", soft: "bg-warning-soft", text: "text-warning", Icon: WifiOff },
};

/** Inline banner: 4 px rule, soft background, icon, one sentence, optional action. No toasts. */
export function Banner({
  tone,
  children,
  action,
  className,
}: {
  tone: Tone;
  children: ReactNode;
  action?: ReactNode;
  className?: string;
}) {
  const { rule, soft, text, Icon } = toneLook[tone];
  return (
    <div
      role={tone === "danger" || tone === "offline" ? "alert" : "status"}
      className={cn("flex items-start gap-3 border-l-4 px-4 py-3 text-body text-ink", rule, soft, className)}
    >
      <Icon aria-hidden className={cn("mt-0.5 size-5 shrink-0", text)} />
      <div className="flex-1">{children}</div>
      {action}
    </div>
  );
}

export type StatusFamily = "success" | "warning" | "danger" | "info" | "neutral";

const dot: Record<StatusFamily, string> = {
  success: "bg-success",
  warning: "bg-warning",
  danger: "bg-danger",
  info: "bg-info",
  neutral: "bg-faint",
};

/** Status as a dot plus the word: colour never carries meaning alone. */
export function StatusText({ family, children }: { family: StatusFamily; children: ReactNode }) {
  return (
    <span className="inline-flex items-center gap-2 whitespace-nowrap">
      <span aria-hidden className={cn("size-2 rounded-full", dot[family])} />
      {children}
    </span>
  );
}

export function Skeleton({ className }: { className?: string }) {
  return <div aria-hidden className={cn("animate-pulse rounded-sm bg-sunken", className)} />;
}

/** Empty, error and no-permission blocks: left-aligned, title, one or two sentences, one action. */
export function StateBlock({
  title,
  children,
  action,
  tone,
}: {
  title: string;
  children?: ReactNode;
  action?: ReactNode;
  tone?: "danger";
}) {
  return (
    <div className="flex max-w-[560px] flex-col items-start gap-3 py-12">
      <h2 className={cn("text-headline font-semibold", tone === "danger" ? "text-danger" : "text-ink")}>{title}</h2>
      {children && <div className="text-body text-muted">{children}</div>}
      {action && <div className="pt-2">{action}</div>}
    </div>
  );
}

export function ErrorState({
  title,
  message,
  retryLabel,
  onRetry,
  retrying,
}: {
  title: string;
  message?: string;
  retryLabel: string;
  onRetry: () => void;
  retrying?: boolean;
}) {
  return (
    <StateBlock
      title={title}
      action={
        <Button variant="secondary" onClick={onRetry} loading={retrying}>
          {retryLabel}
        </Button>
      }
    >
      {message}
    </StateBlock>
  );
}
