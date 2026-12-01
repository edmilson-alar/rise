import { render } from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";

import { AppProviders, routes } from "./app";

/** Renders the Merchant Portal at `path`, signed in when `signedIn` (a stored refresh token). */
export function renderPortal(path: string, { signedIn = true }: { signedIn?: boolean } = {}) {
  localStorage.clear();
  if (signedIn) localStorage.setItem("rise.refresh", "refresh-0");
  const router = createMemoryRouter(routes, { initialEntries: [path] });
  return {
    router,
    ...render(
      <AppProviders>
        <RouterProvider router={router} />
      </AppProviders>,
    ),
  };
}
