import { logout, type AppKind, type Me, type Session } from "@rise/api";
import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";

import type { RiseProblem } from "./problem";
import { SessionManager, type RefreshStorage } from "./session";

export type SignedOutReason = "ended" | "inactive" | "noAccess" | "blocked";

export type AuthState =
  | { status: "loading" }
  | { status: "signedOut"; reason?: SignedOutReason; target?: string; problem?: RiseProblem }
  | { status: "signedIn"; me: Me }
  | { status: "updateRequired" };

interface AuthContextValue {
  state: AuthState;
  online: boolean;
  session: SessionManager;
  /** After a successful verify: store the tokens and enter, if this app admits the user. */
  completeSignIn: (session: Session, target: string) => void;
  signOut: (reason?: SignedOutReason) => Promise<void>;
  hasPermission: (permission: string) => boolean;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export interface AuthProviderProps {
  app: AppKind;
  version: string;
  refreshStorage: RefreshStorage;
  /** Who this app lets in (the core still checks every call). */
  admits?: (me: Me) => boolean;
  language?: () => string;
  children: ReactNode;
}

export function AuthProvider({ app, version, refreshStorage, admits, language, children }: AuthProviderProps) {
  const [state, setState] = useState<AuthState>({ status: "loading" });
  const [online, setOnline] = useState(true);
  const [session] = useState(
    () =>
      new SessionManager({
        app,
        version,
        refreshStorage,
        language,
        onSessionEnded: (problem) =>
          setState({
            status: "signedOut",
            reason: problem.code === "AUTH_USER_BLOCKED" ? "blocked" : "ended",
            problem,
          }),
        onUpdateRequired: () => setState({ status: "updateRequired" }),
        onOnline: setOnline,
      }),
  );

  const enter = useCallback(
    (me: Me, target: string) => {
      if (admits && !admits(me)) {
        void logout().catch(() => undefined);
        session.clear();
        setState({ status: "signedOut", reason: "noAccess", target });
        return;
      }
      setState({ status: "signedIn", me });
    },
    [admits, session],
  );

  useEffect(() => {
    session.install();
    let cancelled = false;
    if (!session.hasRefreshToken) {
      setState({ status: "signedOut" });
      return;
    }
    void session.refresh().then((s) => {
      if (cancelled) return;
      if (s) enter(s.user, s.user.email ?? s.user.phone ?? "");
      else setState((prev) => (prev.status === "loading" ? { status: "signedOut" } : prev));
    });
    return () => {
      cancelled = true;
    };
  }, [session, enter]);

  const value = useMemo<AuthContextValue>(
    () => ({
      state,
      online,
      session,
      completeSignIn: (s, target) => {
        session.save(s);
        enter(s.user, target);
      },
      signOut: async (reason) => {
        try {
          await logout();
        } catch {
          // Signing out works offline: the local session goes either way.
        }
        session.clear();
        setState({ status: "signedOut", reason });
      },
      hasPermission: (permission) => state.status === "signedIn" && state.me.permissions.includes(permission),
    }),
    [state, online, session, enter],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth needs an <AuthProvider>");
  return ctx;
}

/** The signed-in user; only call inside a <RequireAuth> route. */
export function useMe(): Me {
  const { state } = useAuth();
  if (state.status !== "signedIn") throw new Error("useMe outside a signed-in route");
  return state.me;
}
