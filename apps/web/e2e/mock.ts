import type { Page, Route } from "@playwright/test";

export type Reply = { status: number; body?: unknown } | "hang" | "offline";
export type Handler = Reply | ((route: Route, body: unknown, url: URL) => Reply);

/** Answers the API by "METHOD /path" (path after /api/v1); unknown calls get 404. */
export async function mockApi(page: Page, routes: Record<string, Handler>) {
  await page.route("**/api/v1/**", async (route) => {
    const req = route.request();
    const url = new URL(req.url());
    const path = url.pathname.replace(/^.*\/api\/v1/, "");
    const key = `${req.method()} ${path}`;
    const handler = routes[key];
    const body = req.postData() ? JSON.parse(req.postData()!) : undefined;
    const reply = typeof handler === "function" ? handler(route, body, url) : handler;
    if (!reply) return route.fulfill({ status: 404, json: { code: "NOT_FOUND", status: 404 } });
    if (reply === "hang") {
      // Answer long after the screenshot, so the screen stays in its loading state.
      await new Promise((r) => setTimeout(r, 15_000));
      return route.fulfill({ status: 503, json: {} }).catch(() => undefined);
    }
    if (reply === "offline") return route.abort("internetdisconnected");
    return route.fulfill({ status: reply.status, json: reply.body ?? {} });
  });
}

export const problem = (status: number, code: string, extra: Record<string, unknown> = {}) => ({
  status,
  body: { type: "about:blank", title: code, status, code, ...extra },
});

export const me = (overrides: Record<string, unknown> = {}) => ({
  id: "0190a3c4-0000-7000-8000-000000000001",
  firstName: "Ana",
  lastName: "Machava",
  email: "ana.machava@rise.co.mz",
  language: "pt",
  profileComplete: true,
  roles: [{ role: "platform-admin" }],
  permissions: ["STAFF_MANAGE", "SETTINGS_CHANGE", "AUDIT_VIEW"],
  ...overrides,
});

export const session = (user = me()) => ({
  status: 200,
  body: {
    accessToken: "a",
    accessExpiresAt: "2026-12-01T12:15:00Z",
    refreshToken: "r2",
    refreshExpiresAt: "2026-12-02T00:00:00Z",
    user,
  },
});

/** Starts signed in: a stored refresh token that the mocked /auth/refresh accepts. */
export async function signedIn(page: Page, storage: "sessionStorage" | "localStorage") {
  await page.addInitScript((s) => window[s as "sessionStorage"].setItem("rise.refresh", "r1"), storage);
}

export const shot = (page: Page, name: string) => page.screenshot({ path: `e2e/screenshots/${name}.png` });
