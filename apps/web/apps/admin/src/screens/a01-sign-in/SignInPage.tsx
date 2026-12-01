import { ResetPassword, SetPassword, StaffSignIn, useAuth } from "@rise/auth";
import { useTranslation } from "@rise/i18n";
import { AuthFrame } from "@rise/ui";
import type { ReactNode } from "react";
import { Navigate } from "react-router";

function Frame({ children }: { children: ReactNode }) {
  const { t } = useTranslation();
  return (
    <AuthFrame product="Rise Admin" subtitle={t("auth.adminSubtitle")}>
      {children}
    </AuthFrame>
  );
}

/** A-01: email and password, then the emailed code. */
export function SignInPage() {
  const { state } = useAuth();
  if (state.status === "signedIn") return <Navigate to="/" replace />;
  return (
    <Frame>
      <StaffSignIn />
    </Frame>
  );
}

export function ResetPasswordPage() {
  return (
    <Frame>
      <ResetPassword />
    </Frame>
  );
}

/** From an invitation or reset email: /set-password?token=... */
export function SetPasswordPage() {
  return (
    <Frame>
      <SetPassword />
    </Frame>
  );
}
