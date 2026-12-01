import { getMe } from "@rise/api";
import { afterEach, describe, expect, it } from "vitest";

import { SessionManager } from "./session";
import { fakeApi, fakeMe, fakeSession, problem, type FakeApi } from "./testing";

let api: FakeApi;
afterEach(() => {
  api?.restore();
  localStorage.clear();
  sessionStorage.clear();
});

describe("SessionManager", () => {
  it("refreshes once for concurrent 401s (a reused refresh token revokes the session)", async () => {
    let refreshes = 0;
    api = fakeApi({
      "POST /auth/refresh": async () => {
        refreshes++;
        await new Promise((r) => setTimeout(r, 10));
        return { status: 200, body: { ...fakeSession(), accessToken: "access-2", refreshToken: "refresh-2" } };
      },
      "GET /me": ({ method }) => ({ status: method === "GET" ? 200 : 405, body: fakeMe() }),
    });
    // The first two calls carry no token and get 401 until the refresh happened.
    let authorised = false;
    api.on("GET /me", () => (authorised ? { status: 200, body: fakeMe() } : problem(401, "AUTH_REQUIRED")));
    sessionStorage.setItem("rise.refresh", "refresh-1");
    const s = new SessionManager({ app: "admin", version: "0.2.0", refreshStorage: "session" });
    s.install();
    const refresh = s.refresh.bind(s);
    s.refresh = () => refresh().then((r) => ((authorised = true), r));
    await Promise.all([getMe(), getMe(), getMe()]);
    expect(refreshes).toBe(1);
    expect(sessionStorage.getItem("rise.refresh")).toBe("refresh-2");
    const last = api.calls.filter((c) => c.path === "/me").at(-1)!;
    expect(last.headers.Authorization).toBe("Bearer access-2");
    expect(last.headers["X-App"]).toBe("admin/0.2.0");
  });

  it("keeps the refresh token in localStorage for the portal and sessionStorage for admin", () => {
    new SessionManager({ app: "merchant-portal", version: "0.2.0", refreshStorage: "local" }).save(fakeSession());
    expect(localStorage.getItem("rise.refresh")).toBe("refresh-1");
    new SessionManager({ app: "admin", version: "0.2.0", refreshStorage: "session" }).save(fakeSession());
    expect(sessionStorage.getItem("rise.refresh")).toBe("refresh-1");
  });

  it("ends the session when the refresh is refused (blocked user, reused token)", async () => {
    api = fakeApi({ "POST /auth/refresh": problem(401, "AUTH_USER_BLOCKED") });
    sessionStorage.setItem("rise.refresh", "refresh-1");
    let ended = "";
    const s = new SessionManager({
      app: "admin",
      version: "0.2.0",
      refreshStorage: "session",
      onSessionEnded: (p) => (ended = p.code),
    });
    s.install();
    expect(await s.refresh()).toBeNull();
    expect(ended).toBe("AUTH_USER_BLOCKED");
    expect(sessionStorage.getItem("rise.refresh")).toBeNull();
  });
});
