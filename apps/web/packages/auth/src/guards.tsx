import { useTranslation } from "@rise/i18n";
import { Button, Dialog, DialogContent, Skeleton, StateBlock } from "@rise/ui";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { Navigate, useLocation } from "react-router";

import { useAuth } from "./AuthProvider";

/** Counts down whole seconds; restarts when `seconds` or `key` change. */
export function useCountdown(seconds: number | undefined, key?: unknown): number {
  const [left, setLeft] = useState(seconds ?? 0);
  useEffect(() => {
    setLeft(seconds ?? 0);
    if (!seconds) return;
    const started = Date.now();
    const id = window.setInterval(() => {
      const remaining = Math.max(0, seconds - Math.floor((Date.now() - started) / 1000));
      setLeft(remaining);
      if (remaining === 0) window.clearInterval(id);
    }, 1000);
    return () => window.clearInterval(id);
  }, [seconds, key]);
  return left;
}

/** A page-shaped skeleton while the session is reopened. */
export function PageSkeleton() {
  const { t } = useTranslation();
  return (
    <div className="flex min-h-screen" aria-busy="true" aria-label={t("common.loading")}>
      <div className="w-60 border-r border-line bg-sunken p-4">
        <Skeleton className="mb-6 h-7 w-32" />
        <Skeleton className="mb-2 h-5 w-40" />
        <Skeleton className="mb-2 h-5 w-36" />
      </div>
      <div className="flex-1 p-8">
        <Skeleton className="mb-4 h-7 w-56" />
        <Skeleton className="h-64 w-full" />
      </div>
    </div>
  );
}

export function UpdateRequiredScreen() {
  const { t } = useTranslation();
  return (
    <div className="px-8 py-16">
      <StateBlock
        title={t("common.updateTitle")}
        action={<Button onClick={() => window.location.reload()}>{t("common.reload")}</Button>}
      >
        {t("common.updateBody")}
      </StateBlock>
    </div>
  );
}

/** Route guard: only signed-in users; others go to the sign-in page. */
export function RequireAuth({ children, signInPath = "/sign-in" }: { children: ReactNode; signInPath?: string }) {
  const { state } = useAuth();
  const location = useLocation();
  if (state.status === "loading") return <PageSkeleton />;
  if (state.status === "updateRequired") return <UpdateRequiredScreen />;
  if (state.status === "signedOut") return <Navigate to={signInPath} replace state={{ from: location.pathname }} />;
  return <>{children}</>;
}

/** Inside a route: the screen only for holders of `permission`; others see what is missing. */
export function RequirePermission({
  permission,
  message,
  children,
}: {
  permission: string;
  message?: string;
  children: ReactNode;
}) {
  const { hasPermission } = useAuth();
  const { t } = useTranslation();
  if (!hasPermission(permission)) {
    return <StateBlock title={t("common.noPermissionTitle")}>{message ?? t("common.noPermissionBody")}</StateBlock>;
  }
  return <>{children}</>;
}

const ACTIVITY = ["pointerdown", "keydown", "wheel", "touchstart"] as const;

/**
 * Signs out after `timeoutMs` without activity (ADM-1: 30 minutes), with a warning
 * `warnMs` before. Any input, or "Continuar na sessão", resets the clock.
 */
export function InactivitySignOut({
  timeoutMs = 30 * 60_000,
  warnMs = 2 * 60_000,
}: {
  timeoutMs?: number;
  warnMs?: number;
}) {
  const { state, signOut } = useAuth();
  const { t } = useTranslation();
  const last = useRef(Date.now());
  const [secondsLeft, setSecondsLeft] = useState<number | null>(null);
  const signedIn = state.status === "signedIn";
  const signOutRef = useRef(signOut);
  signOutRef.current = signOut;

  useEffect(() => {
    if (!signedIn) return;
    last.current = Date.now();
    const secondsLeftRef = { current: null as number | null };
    const touch = () => {
      // While the warning shows, only the explicit button continues the session.
      if (secondsLeftRef.current === null) last.current = Date.now();
    };
    ACTIVITY.forEach((e) => window.addEventListener(e, touch, { passive: true }));
    const id = window.setInterval(() => {
      const idle = Date.now() - last.current;
      if (idle >= timeoutMs) {
        window.clearInterval(id);
        void signOutRef.current("inactive");
      } else if (idle >= timeoutMs - warnMs) {
        secondsLeftRef.current = Math.ceil((timeoutMs - idle) / 1000);
        setSecondsLeft(secondsLeftRef.current);
      } else {
        secondsLeftRef.current = null;
        setSecondsLeft(null);
      }
    }, 1000);
    return () => {
      window.clearInterval(id);
      ACTIVITY.forEach((e) => window.removeEventListener(e, touch));
    };
  }, [signedIn, timeoutMs, warnMs]);

  const stay = () => {
    last.current = Date.now();
    setSecondsLeft(null);
  };

  const time = secondsLeft === null ? "" : `${Math.floor(secondsLeft / 60)}:${String(secondsLeft % 60).padStart(2, "0")}`;
  return (
    <Dialog open={secondsLeft !== null} onOpenChange={(open) => !open && stay()}>
      <DialogContent
        title={t("auth.inactiveTitle")}
        description={t("auth.inactiveBody", { time })}
        closeLabel={t("common.close")}
        footer={
          <>
            <Button variant="secondary" onClick={() => void signOut()}>
              {t("common.signOut")}
            </Button>
            <Button onClick={stay}>{t("auth.stay")}</Button>
          </>
        }
      />
    </Dialog>
  );
}
