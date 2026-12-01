import type { Me } from "@rise/api";
import { AuthProvider, RequireAuth } from "@rise/auth";
import { I18nextProvider, initI18n } from "@rise/i18n";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useState, type ReactNode } from "react";
import { Outlet, type RouteObject } from "react-router";

import { HomePage } from "./screens/home/HomePage";
import { SignInPage } from "./screens/p01-sign-in/SignInPage";
import { PortalShell } from "./shell/PortalShell";
import { APP_VERSION } from "./version";

const merchantRoles = new Set(["merchant-owner", "store-manager", "store-staff"]);

/** The portal admits users with a merchant role; the core still checks every call. */
export const admitsMerchant = (me: Me) => me.roles.some((g) => merchantRoles.has(g.role));

export const routes: RouteObject[] = [
  { path: "/sign-in", element: <SignInPage /> },
  {
    element: (
      <RequireAuth>
        <PortalShell>
          <Outlet />
        </PortalShell>
      </RequireAuth>
    ),
    children: [{ index: true, element: <HomePage /> }],
  },
];

export function AppProviders({ children }: { children: ReactNode }) {
  const [i18n] = useState(() => initI18n("pt"));
  const [queryClient] = useState(() => new QueryClient({ defaultOptions: { queries: { retry: 1 } } }));
  return (
    <I18nextProvider i18n={i18n}>
      <QueryClientProvider client={queryClient}>
        <AuthProvider
          app="merchant-portal"
          version={APP_VERSION}
          refreshStorage="local"
          admits={admitsMerchant}
          language={() => i18n.language}
        >
          {children}
        </AuthProvider>
      </QueryClientProvider>
    </I18nextProvider>
  );
}
