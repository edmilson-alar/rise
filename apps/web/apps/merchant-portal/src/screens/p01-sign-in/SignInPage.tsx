import { CodeSignIn, useAuth } from "@rise/auth";
import { useTranslation } from "@rise/i18n";
import { AuthFrame } from "@rise/ui";
import { Navigate } from "react-router";

/** P-01: phone or email, then the code. Remembered in this browser for 30 days. */
export function SignInPage() {
  const { t } = useTranslation();
  const { state } = useAuth();
  if (state.status === "signedIn") return <Navigate to="/" replace />;
  return (
    <AuthFrame product="Merchant Portal" subtitle={t("auth.portalSubtitle")}>
      <CodeSignIn app="merchant-portal" />
    </AuthFrame>
  );
}
