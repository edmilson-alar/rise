import {
  useStaffLogin,
  useStaffPasswordReset,
  useStaffSetPassword,
  useStaffVerify,
  type Session,
  type StaffChallenge,
} from "@rise/api";
import { useTranslation } from "@rise/i18n";
import { Banner, Button, CodeInput, Field, FieldError, Input, PasswordInput } from "@rise/ui";
import { ArrowLeft } from "lucide-react";
import { useState, type FormEvent, type ReactNode } from "react";
import { Link, useSearchParams } from "react-router";

import { useAuth } from "./AuthProvider";
import { useCountdown } from "./guards";
import { problemText, toProblem, type RiseProblem } from "./problem";

const fmt = (s: number) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;

function Title({ children, sub }: { children: ReactNode; sub?: ReactNode }) {
  return (
    <div className="flex flex-col gap-2">
      <h1 className="text-display leading-tight font-semibold">{children}</h1>
      {sub && <p className="text-body text-muted">{sub}</p>}
    </div>
  );
}

/** A-01: email and password, then the emailed code (ADM-1). Locks after 5 wrong passwords. */
export function StaffSignIn({ resetPath = "/reset-password" }: { resetPath?: string }) {
  const { t } = useTranslation();
  const auth = useAuth();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [challenge, setChallenge] = useState<StaffChallenge | null>(null);
  const [code, setCode] = useState("");
  const [problem, setProblem] = useState<RiseProblem | null>(null);
  const login = useStaffLogin();
  const verify = useStaffVerify();

  const lockSeconds =
    problem?.code === "AUTH_ACCOUNT_LOCKED" || problem?.code === "AUTH_CODE_LOCKED" ? problem.retryAfterSeconds : undefined;
  const lockLeft = useCountdown(lockSeconds, problem);
  const locked = lockSeconds !== undefined && lockLeft > 0;

  const submitPassword = async (e: FormEvent) => {
    e.preventDefault();
    if (!email.includes("@") || !password || locked) return;
    setProblem(null);
    try {
      const res = await login.mutateAsync({ data: { email: email.trim(), password } });
      setChallenge(res.data as StaffChallenge);
      setCode("");
    } catch (err) {
      setProblem(toProblem(err));
    }
  };

  const check = async (value: string) => {
    if (!challenge || verify.isPending || locked) return;
    setProblem(null);
    try {
      const res = await verify.mutateAsync({
        data: { challengeId: challenge.challengeId, code: value, device: auth.session.device },
      });
      auth.completeSignIn(res.data as Session, email.trim());
    } catch (err) {
      const p = toProblem(err);
      if (p.code === "AUTH_CHALLENGE_INVALID" || p.code === "AUTH_CODE_EXPIRED") {
        // The challenge is gone: back to the password step, saying why.
        setChallenge(null);
        setPassword("");
      }
      setProblem(p);
      if (p.code !== "NETWORK") setCode("");
    }
  };

  const ended = auth.state.status === "signedOut" ? auth.state.reason : undefined;
  const topBanner =
    !auth.online || problem?.code === "NETWORK" ? (
      <Banner tone="offline">{t("common.errorNetwork")}</Banner>
    ) : ended === "inactive" ? (
      <Banner tone="info">{t("auth.sessionInactive")}</Banner>
    ) : ended === "ended" ? (
      <Banner tone="info">{t("auth.sessionEnded")}</Banner>
    ) : ended === "blocked" ? (
      <Banner tone="danger">{t("auth.userBlocked")}</Banner>
    ) : null;

  if (!challenge) {
    const problemBanner =
      problem && problem.code !== "NETWORK" ? (
        <Banner tone={locked ? "warning" : "danger"}>{problemText(t, problem, lockLeft)}</Banner>
      ) : null;
    return (
      <form onSubmit={submitPassword} className="flex flex-col gap-6" noValidate>
        <Title>{t("auth.signIn")}</Title>
        {topBanner}
        {problemBanner}
        <Field label={t("auth.workEmail")}>
          <Input type="email" autoComplete="username" value={email} onChange={(e) => setEmail(e.target.value)} autoFocus />
        </Field>
        <div className="flex flex-col gap-2">
          <Field label={t("auth.password")}>
            <PasswordInput
              autoComplete="current-password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              showLabel={t("auth.showPassword")}
              hideLabel={t("auth.hidePassword")}
            />
          </Field>
          <Link to={resetPath} className="self-start text-label text-ink underline underline-offset-4">
            {t("auth.forgotPassword")}
          </Link>
        </div>
        <Button
          type="submit"
          className="w-full"
          loading={login.isPending}
          loadingText={t("auth.checking")}
          disabled={!email.includes("@") || !password || locked}
        >
          {t("auth.continue")}
        </Button>
      </form>
    );
  }

  const codeError = problem && !locked && problem.code !== "NETWORK" ? problemText(t, problem) : null;
  return (
    <form
      className="flex flex-col gap-6"
      noValidate
      onSubmit={(e) => {
        e.preventDefault();
        if (code.length === challenge.codeLength) void check(code);
      }}
    >
      <Button
        variant="link"
        className="self-start"
        onClick={() => {
          setChallenge(null);
          setProblem(null);
        }}
      >
        <ArrowLeft aria-hidden className="size-4" />
        {t("auth.backToSignIn")}
      </Button>
      <Title
        sub={t("auth.staffCodeSent", {
          length: challenge.codeLength,
          sentTo: challenge.sentTo,
          minutes: Math.round(challenge.expiresInSeconds / 60),
        })}
      >
        {t("auth.staffCodeTitle")}
      </Title>
      {topBanner}
      <div className="flex flex-col gap-3">
        <CodeInput
          length={challenge.codeLength}
          value={code}
          onChange={(v) => {
            setCode(v);
            if (!locked) setProblem(null);
          }}
          onComplete={(v) => void check(v)}
          label={t("auth.codeLabel", { length: challenge.codeLength })}
          disabled={locked || verify.isPending}
          invalid={Boolean(codeError)}
        />
        {codeError && <FieldError>{codeError}</FieldError>}
      </div>
      {locked && <Banner tone="warning">{t("auth.codeLocked", { time: fmt(lockLeft) })}</Banner>}
      <Button
        type="submit"
        className="w-full"
        loading={verify.isPending}
        loadingText={t("auth.confirming")}
        disabled={code.length !== challenge.codeLength || locked}
      >
        {t("auth.confirm")}
      </Button>
    </form>
  );
}

/** A-01 "reset password": always answers the same way, so it never reveals who is staff. */
export function ResetPassword({ signInPath = "/sign-in" }: { signInPath?: string }) {
  const { t } = useTranslation();
  const [email, setEmail] = useState("");
  const [sentTo, setSentTo] = useState<string | null>(null);
  const [problem, setProblem] = useState<RiseProblem | null>(null);
  const reset = useStaffPasswordReset();

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    if (!email.includes("@")) return;
    setProblem(null);
    try {
      await reset.mutateAsync({ data: { email: email.trim() } });
      setSentTo(email.trim());
    } catch (err) {
      setProblem(toProblem(err));
    }
  };

  return (
    <form onSubmit={submit} className="flex flex-col gap-6" noValidate>
      <Title sub={sentTo ? undefined : t("auth.resetBody")}>{t("auth.resetTitle")}</Title>
      {problem && <Banner tone={problem.code === "NETWORK" ? "offline" : "danger"}>{problemText(t, problem)}</Banner>}
      {sentTo ? (
        <Banner tone="success">{t("auth.resetSent", { email: sentTo })}</Banner>
      ) : (
        <>
          <Field label={t("auth.workEmail")}>
            <Input type="email" autoComplete="email" value={email} onChange={(e) => setEmail(e.target.value)} autoFocus />
          </Field>
          <Button type="submit" className="w-full" loading={reset.isPending} loadingText={t("auth.resetSending")} disabled={!email.includes("@")}>
            {t("auth.resetSend")}
          </Button>
        </>
      )}
      <Link to={signInPath} className="self-start text-label text-ink underline underline-offset-4">
        {t("auth.backToSignIn")}
      </Link>
    </form>
  );
}

/** `/set-password?token=`: from an invitation or a reset link. At least 12 characters. */
export function SetPassword({ signInPath = "/sign-in", resetPath = "/reset-password" }: { signInPath?: string; resetPath?: string }) {
  const { t } = useTranslation();
  const [params] = useSearchParams();
  const token = params.get("token");
  const [password, setPassword] = useState("");
  const [repeat, setRepeat] = useState("");
  const [touched, setTouched] = useState(false);
  const [done, setDone] = useState(false);
  const [problem, setProblem] = useState<RiseProblem | null>(null);
  const save = useStaffSetPassword();

  const tooShort = password.length < 12;
  const mismatch = repeat !== password;

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    setTouched(true);
    if (!token || tooShort || mismatch) return;
    setProblem(null);
    try {
      await save.mutateAsync({ data: { token, password } });
      setDone(true);
    } catch (err) {
      setProblem(toProblem(err));
    }
  };

  const signInLink = (
    <Link to={signInPath} className="self-start text-label text-ink underline underline-offset-4">
      {t("auth.backToSignIn")}
    </Link>
  );

  if (!token) {
    return (
      <div className="flex flex-col gap-6">
        <Title>{t("auth.setTitle")}</Title>
        <Banner tone="warning">{t("auth.linkMissing")}</Banner>
        {signInLink}
      </div>
    );
  }
  if (done) {
    return (
      <div className="flex flex-col gap-6">
        <Title>{t("auth.setTitle")}</Title>
        <Banner tone="success">{t("auth.setDone")}</Banner>
        <Button asChild className="w-full">
          <Link to={signInPath}>{t("auth.signIn")}</Link>
        </Button>
      </div>
    );
  }
  const linkInvalid = problem?.code === "AUTH_LINK_INVALID";
  return (
    <form onSubmit={submit} className="flex flex-col gap-6" noValidate>
      <Title sub={t("auth.setBody")}>{t("auth.setTitle")}</Title>
      {problem && (
        <Banner
          tone={problem.code === "NETWORK" ? "offline" : "danger"}
          action={
            linkInvalid ? (
              <Link to={resetPath} className="text-label font-semibold whitespace-nowrap text-ink underline">
                {t("auth.forgotPassword")}
              </Link>
            ) : undefined
          }
        >
          {problemText(t, problem)}
        </Banner>
      )}
      <Field label={t("auth.newPassword")} hint={t("auth.passwordTooShort")} error={touched && tooShort ? t("auth.passwordTooShort") : null}>
        <PasswordInput
          autoComplete="new-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          showLabel={t("auth.showPassword")}
          hideLabel={t("auth.hidePassword")}
          autoFocus
        />
      </Field>
      <Field label={t("auth.repeatPassword")} error={touched && mismatch ? t("auth.passwordMismatch") : null}>
        <PasswordInput
          autoComplete="new-password"
          value={repeat}
          onChange={(e) => setRepeat(e.target.value)}
          showLabel={t("auth.showPassword")}
          hideLabel={t("auth.hidePassword")}
        />
      </Field>
      <Button type="submit" className="w-full" loading={save.isPending} loadingText={t("auth.setSaving")}>
        {t("auth.setSubmit")}
      </Button>
      {signInLink}
    </form>
  );
}
