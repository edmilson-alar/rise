import { ApiError, configureHttp, refreshSession, type AppKind, type Device, type Session } from "@rise/api";

import { toProblem, type RiseProblem } from "./problem";

/** Where the refresh token lives: the tab (admin, ends with the tab) or the browser (portal). */
export type RefreshStorage = "session" | "local";

export interface SessionConfig {
  app: AppKind;
  version: string;
  refreshStorage: RefreshStorage;
  language?: () => string;
  onSessionEnded?: (problem: RiseProblem) => void;
  onUpdateRequired?: () => void;
  onOnline?: (online: boolean) => void;
}

const REFRESH_KEY = "rise.refresh";
const INSTALLATION_KEY = "rise.installationId";

function storage(kind: RefreshStorage): Storage | null {
  try {
    return kind === "session" ? window.sessionStorage : window.localStorage;
  } catch {
    return null;
  }
}

/** A random id created once per browser; sessions are bound to it. */
export function installationId(): string {
  const s = storage("local");
  const existing = s?.getItem(INSTALLATION_KEY);
  if (existing) return existing;
  const id = crypto.randomUUID().replace(/-/g, "");
  s?.setItem(INSTALLATION_KEY, id);
  return id;
}

/**
 * Tokens and the HTTP hooks. The access token lives only in memory; the refresh token
 * in session or local storage. Refresh tokens are single-use, so concurrent 401s share
 * one refresh (a reused token would revoke the whole session).
 */
export class SessionManager {
  private access: string | null = null;
  private refreshing: Promise<Session | null> | null = null;

  constructor(private readonly config: SessionConfig) {}

  get device(): Device {
    return { installationId: installationId(), platform: "web", appVersion: this.config.version };
  }

  get hasRefreshToken(): boolean {
    return Boolean(storage(this.config.refreshStorage)?.getItem(REFRESH_KEY));
  }

  install(): void {
    configureHttp({
      headers: () => ({
        "X-App": `${this.config.app}/${this.config.version}`,
        "Accept-Language": this.config.language?.() ?? "pt",
        ...(this.access ? { Authorization: `Bearer ${this.access}` } : {}),
      }),
      onUnauthorized: async () => (await this.refresh()) !== null,
      onError: (status, data) => {
        if (status === 426 || (data as { code?: string })?.code === "APP_UPDATE_REQUIRED") this.config.onUpdateRequired?.();
      },
      onOnline: (online) => this.config.onOnline?.(online),
    });
  }

  save(session: Session): void {
    this.access = session.accessToken;
    storage(this.config.refreshStorage)?.setItem(REFRESH_KEY, session.refreshToken);
  }

  clear(): void {
    this.access = null;
    storage(this.config.refreshStorage)?.removeItem(REFRESH_KEY);
  }

  /** New token pair from the stored refresh token; null when the session cannot continue. */
  refresh(): Promise<Session | null> {
    this.refreshing ??= this.doRefresh().finally(() => {
      this.refreshing = null;
    });
    return this.refreshing;
  }

  /**
   * Tabs of the portal share the refresh token (localStorage), so refreshes are also
   * serialised across tabs with a Web Lock; inside the lock the latest token is read,
   * so a tab never sends a token another tab has already used.
   */
  private doRefresh(): Promise<Session | null> {
    const locks = typeof navigator !== "undefined" ? navigator.locks : undefined;
    if (this.config.refreshStorage === "local" && locks) {
      return locks.request("rise.refresh", () => this.refreshNow());
    }
    return this.refreshNow();
  }

  private async refreshNow(): Promise<Session | null> {
    const token = storage(this.config.refreshStorage)?.getItem(REFRESH_KEY);
    if (!token) return null;
    try {
      const response = await refreshSession({ refreshToken: token });
      this.save(response.data as Session);
      return response.data as Session;
    } catch (error) {
      if (error instanceof ApiError && (error.status === 401 || error.status === 403)) {
        this.clear();
        this.config.onSessionEnded?.(toProblem(error));
      }
      return null;
    }
  }
}
