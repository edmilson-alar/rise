import { render } from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";

import { AppProviders, routes } from "./app";

/** Renders Rise Admin at `path`, signed in when `signedIn` (a stored refresh token). */
export function renderAdmin(path: string, { signedIn = true }: { signedIn?: boolean } = {}) {
  sessionStorage.clear();
  if (signedIn) sessionStorage.setItem("rise.refresh", "refresh-0");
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
