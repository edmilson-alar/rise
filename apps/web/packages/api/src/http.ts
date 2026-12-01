/**
 * Single HTTP entry point for the generated client. The API base URL comes from the build
 * (VITE_API_BASE_URL), so staging and production builds differ only by configuration.
 * Authentication headers are added here from Sprint 2.
 */
export const apiBaseUrl: string =
  (import.meta.env.VITE_API_BASE_URL as string | undefined) ??
  "https://rise-api.91-108-113-173.sslip.io/api/v1";

export async function riseFetch<T>(url: string, options: RequestInit): Promise<T> {
  const response = await fetch(`${apiBaseUrl}${url}`, {
    ...options,
    headers: { Accept: "application/json", ...options.headers },
  });
  const body = [204, 205, 304].includes(response.status) ? null : await response.text();
  const data = body ? JSON.parse(body) : {};
  if (!response.ok) {
    throw Object.assign(new Error(`API error ${response.status}`), { status: response.status, data });
  }
  return { data, status: response.status, headers: response.headers } as T;
}
