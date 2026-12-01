import { ApiError, NetworkError, type Problem } from "@rise/api";
import { formatDuration, type TFunction } from "@rise/i18n";

/** What a screen needs from a failure: the stable code, the core's words and the numbers. */
export interface RiseProblem {
  status: number;
  code: string;
  detail?: string;
  retryAfterSeconds?: number;
  attemptsLeft?: number;
}

export const NETWORK = "NETWORK";

export function toProblem(error: unknown): RiseProblem {
  if (error instanceof NetworkError) return { status: 0, code: NETWORK };
  if (error instanceof ApiError) {
    const p = (error.data ?? {}) as Partial<Problem>;
    return {
      status: error.status,
      code: p.code ?? "UNKNOWN",
      detail: p.detail,
      retryAfterSeconds: p.retryAfterSeconds,
      attemptsLeft: p.attemptsLeft,
    };
  }
  return { status: 0, code: "UNKNOWN" };
}

/**
 * The sentence to show: our words when the screen adds live numbers (attempts,
 * countdowns), otherwise the core's `detail`, otherwise a plain fallback.
 */
export function problemText(t: TFunction, p: RiseProblem, secondsLeft?: number): string {
  const time = formatDuration(secondsLeft ?? p.retryAfterSeconds ?? 0);
  switch (p.code) {
    case NETWORK:
      return t("common.errorNetwork");
    case "AUTH_INVALID_PHONE":
      return p.detail ?? t("auth.invalidPhone");
    case "AUTH_INVALID_EMAIL":
      return p.detail ?? t("auth.invalidEmail");
    case "AUTH_CODE_INVALID":
      return p.attemptsLeft !== undefined ? t("auth.codeWrong", { count: p.attemptsLeft }) : (p.detail ?? t("common.errorGeneric"));
    case "AUTH_CODE_EXPIRED":
      return t("auth.codeExpired");
    case "AUTH_CODE_LOCKED":
      return t("auth.codeLocked", { time });
    case "AUTH_TOO_MANY_REQUESTS":
    case "AUTH_RESEND_TOO_SOON":
      return t("auth.tooManyRequests", { time });
    case "AUTH_USER_BLOCKED":
      return p.detail ?? t("auth.userBlocked");
    case "AUTH_BAD_CREDENTIALS":
      return p.detail ?? t("auth.badCredentials");
    case "AUTH_ACCOUNT_LOCKED":
      return t("auth.accountLocked", { time });
    case "AUTH_CHALLENGE_INVALID":
      return t("auth.challengeInvalid");
    case "AUTH_LINK_INVALID":
      return t("auth.linkInvalid");
    case "AUTH_REFRESH_INVALID":
    case "AUTH_REFRESH_REUSED":
    case "AUTH_REQUIRED":
      return t("auth.sessionEnded");
    case "CONFLICT_VERSION":
      return t("admin.staff.conflict");
    default:
      return p.detail ?? t("common.errorGeneric");
  }
}
