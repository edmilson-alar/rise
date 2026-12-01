import type { Me } from "@rise/api";
import { AuthProvider, RequireAuth, RequirePermission } from "@rise/auth";
import { I18nextProvider, initI18n, useTranslation } from "@rise/i18n";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useState, type ReactNode } from "react";
import { Outlet, type RouteObject } from "react-router";

import { PERMISSIONS } from "./nav";
import { ResetPasswordPage, SetPasswordPage, SignInPage } from "./screens/a01-sign-in/SignInPage";
import { StaffPage } from "./screens/a23-staff/StaffPage";
import { HomePage } from "./screens/home/HomePage";
import { AdminShell } from "./shell/AdminShell";
import { APP_VERSION } from "./version";

const staffRoles = new Set(["operations-agent", "finance-officer", "platform-admin"]);

/** Rise Admin admits Rise staff only; the core still checks every call. */
export const admitsStaff = (me: Me) => me.roles.some((g) => staffRoles.has(g.role));

function StaffRoute() {
  const { t } = useTranslation();
  return (
    <RequirePermission permission={PERMISSIONS.staffManage} message={t("admin.staff.noPermission")}>
      <StaffPage />
    </RequirePermission>
  );
}

export const routes: RouteObject[] = [
  { path: "/sign-in", element: <SignInPage /> },
  { path: "/reset-password", element: <ResetPasswordPage /> },
  // The invitation and reset emails link here: /set-password?token=...
  { path: "/set-password", element: <SetPasswordPage /> },
  {
    element: (
      <RequireAuth>
        <AdminShell>
          <Outlet />
        </AdminShell>
      </RequireAuth>
    ),
    children: [
      { index: true, element: <HomePage /> },
      { path: "staff", element: <StaffRoute /> },
    ],
  },
];

export function AppProviders({ children }: { children: ReactNode }) {
  const [i18n] = useState(() => initI18n("pt"));
  const [queryClient] = useState(() => new QueryClient({ defaultOptions: { queries: { retry: 1 } } }));
  return (
    <I18nextProvider i18n={i18n}>
      <QueryClientProvider client={queryClient}>
        <AuthProvider
          app="admin"
          version={APP_VERSION}
          refreshStorage="session"
          admits={admitsStaff}
          language={() => i18n.language}
        >
          {children}
        </AuthProvider>
      </QueryClientProvider>
    </I18nextProvider>
  );
}
