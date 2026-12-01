import { fakeApi, fakeMe, fakeSession, problem, type FakeApi } from "@rise/auth/testing";
import { act, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it, vi } from "vitest";

import { renderAdmin } from "../../test-utils";

let api: FakeApi;
afterEach(() => {
  api?.restore();
  vi.useRealTimers();
});

const challenge = {
  status: 200,
  body: { challengeId: "0190a3c4-0000-7000-8000-0000000000c1", sentTo: "a***@rise.co.mz", codeLength: 6, expiresInSeconds: 300 },
};

async function signIn(user: ReturnType<typeof userEvent.setup>) {
  await user.type(await screen.findByLabelText("Email de trabalho"), "ana@rise.co.mz");
  await user.type(screen.getByLabelText("Palavra-passe", { selector: "input" }), "uma frase longa");
  await user.click(screen.getByRole("button", { name: "Continuar" }));
}

describe("A-01 sign in", () => {
  it("ADM_1_needs_password_and_emailed_code", async () => {
    const user = userEvent.setup();
    api = fakeApi({
      "POST /auth/staff/login": challenge,
      "POST /auth/staff/verify": { status: 200, body: fakeSession() },
      "GET /admin/staff": { status: 200, body: { items: [], page: 0, size: 20, total: 0 } },
    });
    renderAdmin("/sign-in", { signedIn: false });
    await signIn(user);
    expect(await screen.findByText(/Enviámos um código de 6 dígitos para a\*\*\*@rise.co.mz/)).toBeTruthy();
    await user.type(screen.getByLabelText("Código de 6 dígitos"), "123456");
    expect(await screen.findByRole("heading", { name: "Equipa e funções" })).toBeTruthy();
    const verify = api.calls.find((c) => c.path === "/auth/staff/verify")!;
    expect(verify.body).toMatchObject({ code: "123456", device: { platform: "web", appVersion: "0.2.0" } });
    expect(verify.headers["X-App"]).toBe("admin/0.2.0");
    expect(sessionStorage.getItem("rise.refresh")).toBe("refresh-1");
  });

  it("ADM_1_locks_after_5_wrong_passwords_with_a_countdown", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/staff/login": problem(423, "AUTH_ACCOUNT_LOCKED", { retryAfterSeconds: 900 }) });
    renderAdmin("/sign-in", { signedIn: false });
    await signIn(user);
    expect(await screen.findByText("Conta bloqueada depois de 5 tentativas erradas. Pode tentar de novo em 15:00.")).toBeTruthy();
    expect((screen.getByRole("button", { name: "Continuar" }) as HTMLButtonElement).disabled).toBe(true);
  });

  it("ADM_1_wrong_code_shows_attempts_left", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/staff/login": challenge, "POST /auth/staff/verify": problem(400, "AUTH_CODE_INVALID", { attemptsLeft: 1 }) });
    renderAdmin("/sign-in", { signedIn: false });
    await signIn(user);
    await user.type(await screen.findByLabelText("Código de 6 dígitos"), "000000");
    expect(await screen.findByText("Código errado. Tem mais 1 tentativa.")).toBeTruthy();
  });

  it("ADM_1_expired_challenge_goes_back_to_the_password", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/staff/login": challenge, "POST /auth/staff/verify": problem(400, "AUTH_CHALLENGE_INVALID") });
    renderAdmin("/sign-in", { signedIn: false });
    await signIn(user);
    await user.type(await screen.findByLabelText("Código de 6 dígitos"), "000000");
    expect(await screen.findByText(/Este pedido de entrada expirou/)).toBeTruthy();
    expect(screen.getByLabelText("Email de trabalho")).toBeTruthy();
  });

  it("A_01_reset_password_never_reveals_who_is_staff", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/staff/password-reset": { status: 202 } });
    renderAdmin("/reset-password", { signedIn: false });
    await user.type(await screen.findByLabelText("Email de trabalho"), "quem@exemplo.com");
    await user.click(screen.getByRole("button", { name: "Enviar link" }));
    expect(await screen.findByText(/Se quem@exemplo.com pertencer à equipa Rise, enviámos um link/)).toBeTruthy();
  });

  it("A_01_set_password_reads_the_token_and_needs_12_characters", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/staff/password": { status: 204 } });
    renderAdmin("/set-password?token=tok-123", { signedIn: false });
    await user.type(await screen.findByLabelText("Palavra-passe nova", { selector: "input" }), "curta");
    await user.click(screen.getByRole("button", { name: "Guardar palavra-passe" }));
    expect(screen.getAllByText("Use pelo menos 12 caracteres.").length).toBeGreaterThan(0);
    expect(screen.getByText("As duas palavras-passe não são iguais.")).toBeTruthy();
    await user.clear(screen.getByLabelText("Palavra-passe nova", { selector: "input" }));
    await user.type(screen.getByLabelText("Palavra-passe nova", { selector: "input" }), "o meu cajueiro tem flores");
    await user.type(screen.getByLabelText("Repita a palavra-passe", { selector: "input" }), "o meu cajueiro tem flores");
    await user.click(screen.getByRole("button", { name: "Guardar palavra-passe" }));
    expect(await screen.findByText(/Palavra-passe guardada/)).toBeTruthy();
    expect(api.calls.find((c) => c.path === "/auth/staff/password")!.body).toEqual({ token: "tok-123", password: "o meu cajueiro tem flores" });
  });

  it("A_01_set_password_with_an_old_link_points_to_reset", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/staff/password": problem(400, "AUTH_LINK_INVALID") });
    renderAdmin("/set-password?token=old", { signedIn: false });
    await user.type(await screen.findByLabelText("Palavra-passe nova", { selector: "input" }), "o meu cajueiro tem flores");
    await user.type(screen.getByLabelText("Repita a palavra-passe", { selector: "input" }), "o meu cajueiro tem flores");
    await user.click(screen.getByRole("button", { name: "Guardar palavra-passe" }));
    expect(await screen.findByText(/Este link já não é válido/)).toBeTruthy();
    expect(screen.getByRole("link", { name: "Esqueceu a palavra-passe?" })).toBeTruthy();
  });
});

describe("Admin shell", () => {
  it("ADM_1_shows_the_signed_in_user_and_role", async () => {
    api = fakeApi({
      "POST /auth/refresh": { status: 200, body: fakeSession() },
      "GET /admin/staff": { status: 200, body: { items: [], page: 0, size: 20, total: 0 } },
    });
    renderAdmin("/staff");
    expect(await screen.findByText("Ana Machava")).toBeTruthy();
    expect(screen.getByText("Administrador da plataforma")).toBeTruthy();
  });

  it("navigation shows only what the permissions allow", async () => {
    api = fakeApi({
      "POST /auth/refresh": {
        status: 200,
        body: fakeSession(fakeMe({ roles: [{ role: "operations-agent" }], permissions: ["ORDER_VIEW"] })),
      },
    });
    renderAdmin("/");
    expect(await screen.findByText(/chegam nas próximas versões/)).toBeTruthy();
    expect(screen.queryByRole("link", { name: "Equipa e funções" })).toBeNull();
    expect(screen.queryByText("Configuração")).toBeNull();
  });

  it("ADM_1_signs_out_after_30_minutes_without_activity", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    api = fakeApi({
      "POST /auth/refresh": { status: 200, body: fakeSession() },
      "POST /auth/logout": { status: 204 },
      "GET /admin/staff": { status: 200, body: { items: [], page: 0, size: 20, total: 0 } },
    });
    renderAdmin("/staff");
    await screen.findByRole("heading", { name: "Equipa e funções" });
    await act(async () => {
      await vi.advanceTimersByTimeAsync(28 * 60_000 + 2_000);
    });
    expect(await screen.findByText("Ainda está a trabalhar?")).toBeTruthy();
    await act(async () => {
      await vi.advanceTimersByTimeAsync(2 * 60_000);
    });
    await waitFor(() => expect(screen.getByText(/30 minutos sem atividade/)).toBeTruthy());
    expect(api.calls.some((c) => c.path === "/auth/logout")).toBe(true);
    expect(sessionStorage.getItem("rise.refresh")).toBeNull();
  });

  it("a reused refresh token ends the session with a message", async () => {
    api = fakeApi({ "POST /auth/refresh": problem(401, "AUTH_REFRESH_REUSED") });
    renderAdmin("/staff");
    expect(await screen.findByText("A sessão terminou. Entre de novo para continuar.")).toBeTruthy();
  });
});
