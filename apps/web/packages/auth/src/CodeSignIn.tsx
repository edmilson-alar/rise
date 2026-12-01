import { useRequestCode, useVerifyCode, type AppKind, type CodeSent, type Session } from "@rise/api";
import { formatPhone, useTranslation } from "@rise/i18n";
import { Banner, Button, CodeInput, Field, FieldError, Input, PhoneInput, Segmented } from "@rise/ui";
import { ArrowLeft } from "lucide-react";
import { useState, type FormEvent } from "react";

import { useAuth } from "./AuthProvider";
import { useCountdown } from "./guards";
import { problemText, toProblem, type RiseProblem } from "./problem";

type Mode = "phone" | "email";

/**
 * P-01: phone or email, then the one-time code. The core decides validity, limits and
 * locks; the screen shows what it said and keeps what was typed after a network failure.
 */
export function CodeSignIn({ app }: { app: AppKind }) {
  const { t } = useTranslation();
  const auth = useAuth();
  const [mode, setMode] = useState<Mode>("phone");
  const [phone, setPhone] = useState("");
  const [email, setEmail] = useState("");
  const [sent, setSent] = useState<CodeSent | null>(null);
  const [sendCount, setSendCount] = useState(0);
  const [code, setCode] = useState("");
  const [problem, setProblem] = useState<RiseProblem | null>(null);
  const [locked, setLocked] = useState<{ seconds: number; n: number } | null>(null);
  const request = useRequestCode();
  const verify = useVerifyCode();

  const digits = phone.replace(/\D/g, "");
  const target = mode === "phone" ? `+258${digits}` : email.trim();
  const complete = mode === "phone" ? digits.length === 9 : email.includes("@");

  // AUTH_CODE_LOCKED can also answer a request (429) during the 5-minute lock.
  const wait =
    problem?.code === "AUTH_TOO_MANY_REQUESTS" ||
    problem?.code === "AUTH_RESEND_TOO_SOON" ||
    (problem?.code === "AUTH_CODE_LOCKED" && !sent);
  const waitLeft = useCountdown(wait ? problem?.retryAfterSeconds : undefined, problem);
  const resendLeft = useCountdown(sent?.resendAfterSeconds, sendCount);
  const lockLeft = useCountdown(locked?.seconds, locked?.n);
  const isLocked = locked !== null && lockLeft > 0;

  const send = async (channel?: "sms") => {
    setProblem(null);
    try {
      const res = await request.mutateAsync({ data: { target: sent?.target ?? target, app, channel } });
      setSent(res.data as CodeSent);
      setSendCount((n) => n + 1);
      setCode("");
      setLocked(null);
    } catch (e) {
      const p = toProblem(e);
      setProblem(p);
      if (p.code === "AUTH_CODE_LOCKED" && sent) setLocked({ seconds: p.retryAfterSeconds ?? 300, n: Date.now() });
    }
  };

  const check = async (value: string) => {
    if (!sent || verify.isPending || isLocked) return;
    setProblem(null);
    try {
      const res = await verify.mutateAsync({
        data: { target: sent.target, code: value, app, device: auth.session.device },
      });
      auth.completeSignIn(res.data as Session, sent.target);
    } catch (e) {
      const p = toProblem(e);
      setProblem(p);
      if (p.code === "AUTH_CODE_LOCKED") setLocked({ seconds: p.retryAfterSeconds ?? 300, n: Date.now() });
      if (p.code !== "NETWORK") setCode("");
    }
  };

  const ended = auth.state.status === "signedOut" ? auth.state : null;
  const shownTarget = (v: string) => (v.includes("@") ? v : formatPhone(v));

  const banner = !auth.online || problem?.code === "NETWORK" ? (
    <Banner tone="offline">{t("common.errorNetwork")}</Banner>
  ) : problem?.code === "AUTH_NO_ACCESS" || ended?.reason === "noAccess" ? (
    <Banner tone="warning">
      {t("auth.portalNoAccess", { target: shownTarget(sent?.target ?? ended?.target ?? target) })}
    </Banner>
  ) : ended?.reason === "ended" || ended?.reason === "blocked" ? (
    <Banner tone={ended.reason === "blocked" ? "danger" : "info"}>
      {ended.reason === "blocked" ? t("auth.userBlocked") : t("auth.sessionEnded")}
    </Banner>
  ) : null;

  if (!sent) {
    const fieldError = problem && !wait && problem.code !== "NETWORK" ? problemText(t, problem) : null;
    const submit = (e: FormEvent) => {
      e.preventDefault();
      if (complete && !wait) void send();
    };
    return (
      <form onSubmit={submit} className="flex flex-col gap-6" noValidate>
        <h1 className="text-display leading-tight font-semibold">{t("auth.signIn")}</h1>
        {banner}
        <Segmented
          label={t("auth.signIn")}
          value={mode}
          onChange={(m) => {
            setMode(m);
            setProblem(null);
          }}
          options={[
            { value: "phone", label: t("auth.tabPhone") },
            { value: "email", label: t("auth.tabEmail") },
          ]}
        />
        {mode === "phone" ? (
          <Field label={t("auth.phone")} hint={t("auth.phoneHint")} error={fieldError}>
            <PhoneInput value={phone} onValueChange={setPhone} autoFocus />
          </Field>
        ) : (
          <Field label={t("auth.email")} hint={t("auth.emailHint")} error={fieldError}>
            <Input type="email" autoComplete="email" value={email} onChange={(e) => setEmail(e.target.value)} autoFocus />
          </Field>
        )}
        {wait && waitLeft > 0 && <Banner tone="warning">{problemText(t, problem!, waitLeft)}</Banner>}
        <Button
          type="submit"
          className="w-full"
          loading={request.isPending}
          loadingText={t("auth.requesting")}
          disabled={!complete || (wait && waitLeft > 0)}
        >
          {t("auth.requestCode")}
        </Button>
      </form>
    );
  }

  const sentLine =
    sent.channel === "email"
      ? t("auth.codeSentEmail", { length: sent.codeLength, target: sent.target })
      : sent.channel === "sms"
        ? t("auth.codeSentSms", { length: sent.codeLength, target: formatPhone(sent.target) })
        : t("auth.codeSentWhatsapp", { length: sent.codeLength, target: formatPhone(sent.target) });
  const codeError =
    problem && !isLocked && !wait && problem.code !== "NETWORK" && problem.code !== "AUTH_NO_ACCESS"
      ? problemText(t, problem)
      : null;
  const canResend = resendLeft === 0 && !(wait && waitLeft > 0) && !isLocked;

  return (
    <form
      className="flex flex-col gap-6"
      noValidate
      onSubmit={(e) => {
        e.preventDefault();
        if (code.length === sent.codeLength) void check(code);
      }}
    >
      <Button
        variant="link"
        className="self-start"
        onClick={() => {
          setSent(null);
          setProblem(null);
          setCode("");
        }}
      >
        <ArrowLeft aria-hidden className="size-4" />
        {t("auth.changeTarget")}
      </Button>
      <div className="flex flex-col gap-2">
        <h1 className="text-display leading-tight font-semibold">{t("auth.codeTitle")}</h1>
        <p className="text-body text-muted">{sentLine}</p>
      </div>
      {banner}
      <div className="flex flex-col gap-3">
        <CodeInput
          length={sent.codeLength}
          value={code}
          onChange={(v) => {
            setCode(v);
            if (problem?.code !== "AUTH_CODE_LOCKED") setProblem(null);
          }}
          onComplete={(v) => void check(v)}
          label={t("auth.codeLabel", { length: sent.codeLength })}
          disabled={isLocked || verify.isPending}
          invalid={Boolean(codeError)}
        />
        {codeError && <FieldError>{codeError}</FieldError>}
      </div>
      {isLocked && <Banner tone="warning">{t("auth.codeLocked", { time: fmt(lockLeft) })}</Banner>}
      {wait && waitLeft > 0 && <Banner tone="warning">{problemText(t, problem!, waitLeft)}</Banner>}
      <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-label">
        {canResend ? (
          <>
            <Button variant="link" onClick={() => void send()} disabled={request.isPending}>
              {t("auth.resend")}
            </Button>
            {sent.channel !== "email" && sent.channel !== "sms" && (
              <Button variant="link" onClick={() => void send("sms")} disabled={request.isPending}>
                {t("auth.useSms")}
              </Button>
            )}
          </>
        ) : (
          !isLocked && <span className="text-muted">{t("auth.resendIn", { time: fmt(resendLeft) })}</span>
        )}
      </div>
      <Button
        type="submit"
        className="w-full"
        loading={verify.isPending}
        loadingText={t("auth.confirming")}
        disabled={code.length !== sent.codeLength || isLocked}
      >
        {t("auth.confirm")}
      </Button>
    </form>
  );
}

const fmt = (s: number) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
