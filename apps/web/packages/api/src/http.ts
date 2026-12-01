/**
 * Single HTTP entry point for the generated client. The API base URL comes from the build
 * (VITE_API_BASE_URL), so staging and production builds differ only by configuration.
 * `@rise/auth` plugs in the headers (X-App, Accept-Language, bearer token) and the
 * refresh-on-401 through `configureHttp`.
 */
export const apiBaseUrl: string =
  (import.meta.env.VITE_API_BASE_URL as string | undefined) ??
  "https://rise-api.91-108-113-173.sslip.io/api/v1";

export interface HttpHooks {
  /** Extra headers for every request (X-App, Accept-Language, Authorization). */
  headers?: (url: string) => Record<string, string>;
  /** Called on a 401 from a protected call; resolve true after a successful refresh to retry once. */
  onUnauthorized?: (url: string) => Promise<boolean>;
  /** Sees every failed response (for example 426 APP_UPDATE_REQUIRED). */
  onError?: (status: number, data: unknown) => void;
  /** Network state: false when a request could not reach the server. */
  onOnline?: (online: boolean) => void;
}

let hooks: HttpHooks = {};

export function configureHttp(next: HttpHooks): void {
  hooks = next;
}

/** Thrown for every non-2xx answer; `data` is the RFC 7807 problem when the core sent one. */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly data: unknown,
  ) {
    super(`API error ${status}`);
  }
}

/** Thrown when the server could not be reached. */
export class NetworkError extends Error {
  constructor() {
    super("Network error");
  }
}

const isPublic = (url: string) => url.startsWith("/public/") || (url.startsWith("/auth/") && url !== "/auth/logout");

export async function riseFetch<T>(url: string, options: RequestInit): Promise<T> {
  const send = async () => {
    try {
      const response = await fetch(`${apiBaseUrl}${url}`, {
        ...options,
        headers: { Accept: "application/json", ...hooks.headers?.(url), ...options.headers },
      });
      hooks.onOnline?.(true);
      return response;
    } catch (error) {
      // A cancelled query (page left, newer search) is not a lost connection.
      if (error instanceof DOMException && error.name === "AbortError") throw error;
      hooks.onOnline?.(false);
      throw new NetworkError();
    }
  };

  let response = await send();
  if (response.status === 401 && !isPublic(url) && hooks.onUnauthorized && (await hooks.onUnauthorized(url))) {
    response = await send();
  }
  const body = [204, 205, 304].includes(response.status) ? null : await response.text();
  let data: unknown = {};
  if (body) {
    try {
      data = JSON.parse(body);
    } catch {
      data = { detail: body };
    }
  }
  if (!response.ok) {
    hooks.onError?.(response.status, data);
    throw new ApiError(response.status, data);
  }
  return { data, status: response.status, headers: response.headers } as T;
}
