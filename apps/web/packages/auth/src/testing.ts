/**
 * A fake core for tests and screenshots: answers fetch calls by "METHOD /path".
 * The real backend is built in parallel; tests never reach the network.
 */
import type { Me, Session } from "@rise/api";

export interface FakeResponse {
  status: number;
  body?: unknown;
  /** Never answers (to show loading states). */
  hang?: boolean;
  /** Fails like a dropped connection. */
  networkError?: boolean;
}

export type FakeHandler = (request: { method: string; path: string; query: URLSearchParams; body: unknown }) =>
  | FakeResponse
  | Promise<FakeResponse>;

export interface FakeApi {
  calls: { method: string; path: string; body: unknown; headers: Record<string, string> }[];
  on: (route: string, handler: FakeHandler | FakeResponse) => void;
  restore: () => void;
}

/** Replaces `fetch`. Unknown routes answer 404 so a missing handler is obvious in a test. */
export function fakeApi(routes: Record<string, FakeHandler | FakeResponse> = {}): FakeApi {
  const table = new Map(Object.entries(routes));
  const calls: FakeApi["calls"] = [];
  const original = globalThis.fetch;
  globalThis.fetch = (async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = new URL(typeof input === "string" ? input : input instanceof URL ? input.href : input.url);
    const path = url.pathname.replace(/^.*\/api\/v1/, "");
    const method = (init?.method ?? "GET").toUpperCase();
    const body = typeof init?.body === "string" ? JSON.parse(init.body) : undefined;
    const headers = Object.fromEntries(Object.entries((init?.headers ?? {}) as Record<string, string>));
    calls.push({ method, path, body, headers });
    const entry =
      table.get(`${method} ${path}`) ??
      [...table.entries()].find(([k]) => k.endsWith("*") && `${method} ${path}`.startsWith(k.slice(0, -1)))?.[1];
    const res = typeof entry === "function" ? await entry({ method, path, query: url.searchParams, body }) : entry;
    if (!res) return new Response(JSON.stringify({ code: "NOT_FOUND", status: 404 }), { status: 404 });
    if (res.hang) return new Promise<Response>(() => undefined);
    if (res.networkError) throw new TypeError("Failed to fetch");
    return new Response(res.status === 204 || res.body === undefined ? null : JSON.stringify(res.body), {
      status: res.status,
      headers: { "Content-Type": "application/json" },
    });
  }) as typeof fetch;
  return {
    calls,
    on: (route, handler) => table.set(route, handler),
    restore: () => {
      globalThis.fetch = original;
    },
  };
}

export function problem(status: number, code: string, extra: Record<string, unknown> = {}): FakeResponse {
  return { status, body: { type: "about:blank", title: code, status, code, ...extra } };
}

export function fakeMe(overrides: Partial<Me> = {}): Me {
  return {
    id: "0190a3c4-0000-7000-8000-000000000001",
    firstName: "Ana",
    lastName: "Machava",
    email: "ana.machava@rise.co.mz",
    language: "pt",
    profileComplete: true,
    roles: [{ role: "platform-admin" }],
    permissions: ["STAFF_MANAGE", "SETTINGS_CHANGE", "AUDIT_VIEW"],
    ...overrides,
  };
}

export function fakeSession(me: Me = fakeMe()): Session {
  return {
    accessToken: "access-1",
    accessExpiresAt: "2026-12-01T12:15:00Z",
    refreshToken: "refresh-1",
    refreshExpiresAt: "2026-12-02T00:00:00Z",
    user: me,
  };
}
