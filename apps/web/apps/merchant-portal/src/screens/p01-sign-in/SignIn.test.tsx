import { fakeApi, fakeMe, fakeSession, problem, type FakeApi } from "@rise/auth/testing";
import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it } from "vitest";

import { renderPortal } from "../../test-utils";

const owner = fakeMe({
  firstName: "Helena",
  lastName: "Tembe",
  email: "helena@padariatembe.co.mz",
  roles: [{ role: "merchant-owner" }],
  permissions: [],
});

const sent = (body: Record<string, unknown> = {}) => ({
  status: 202,
  body: { target: "+258841234567", channel: "whatsapp", codeLength: 4, expiresInSeconds: 300, resendAfterSeconds: 30, ...body },
});

let api: FakeApi;
afterEach(() => api?.restore());

async function requestPhone(user: ReturnType<typeof userEvent.setup>, digits = "841234567") {
  await user.type(await screen.findByLabelText("Número de telefone"), digits);
  await user.click(screen.getByRole("button", { name: "Receber código" }));
}

describe("P-01 sign in", () => {
  it("P_01_phone_then_code_opens_the_dashboard_and_remembers_the_browser", async () => {
    const user = userEvent.setup();
    api = fakeApi({
      "POST /auth/code/request": sent(),
      "POST /auth/code/verify": { status: 200, body: fakeSession(owner) },
    });
    renderPortal("/sign-in", { signedIn: false });
    await requestPhone(user);
    expect(api.calls[0]!.body).toEqual({ target: "+258841234567", app: "merchant-portal" });
    expect(await screen.findByText("Enviámos um código de 4 dígitos por WhatsApp para +258 84 123 4567.")).toBeTruthy();
    await user.type(screen.getByLabelText("Código de 4 dígitos"), "4821");
    expect(await screen.findByText("Ainda não há pedidos")).toBeTruthy();
    expect(screen.getByText("Helena Tembe")).toBeTruthy();
    expect(screen.getByText("Dono da loja")).toBeTruthy();
    expect(localStorage.getItem("rise.refresh")).toBe("refresh-1");
  });

  it("P_01_email_alternative", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/code/request": sent({ target: "helena@padariatembe.co.mz", channel: "email" }) });
    renderPortal("/sign-in", { signedIn: false });
    await user.click(await screen.findByRole("radio", { name: "Email" }));
    await user.type(screen.getByLabelText("Email"), "helena@padariatembe.co.mz");
    await user.click(screen.getByRole("button", { name: "Receber código" }));
    expect(await screen.findByText("Enviámos um código de 4 dígitos para helena@padariatembe.co.mz.")).toBeTruthy();
  });

  it("BR_1_invalid_number_shows_the_core_message", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/code/request": problem(400, "AUTH_INVALID_PHONE", { detail: "Número inválido." }) });
    renderPortal("/sign-in", { signedIn: false });
    await requestPhone(user, "821234567");
    expect(await screen.findByText("Número inválido.")).toBeTruthy();
  });

  it("P_01_locks_after_three_wrong_codes", async () => {
    const user = userEvent.setup();
    let tries = 0;
    api = fakeApi({
      "POST /auth/code/request": sent(),
      "POST /auth/code/verify": () =>
        ++tries < 3
          ? problem(400, "AUTH_CODE_INVALID", { attemptsLeft: 3 - tries })
          : problem(423, "AUTH_CODE_LOCKED", { retryAfterSeconds: 300 }),
    });
    renderPortal("/sign-in", { signedIn: false });
    await requestPhone(user);
    const code = await screen.findByLabelText("Código de 4 dígitos");
    await user.type(code, "1111");
    expect(await screen.findByText("Código errado. Tem mais 2 tentativas.")).toBeTruthy();
    await user.type(code, "2222");
    expect(await screen.findByText("Código errado. Tem mais 1 tentativa.")).toBeTruthy();
    await user.type(code, "3333");
    expect(await screen.findByText("Demasiadas tentativas erradas. Pode tentar de novo em 5:00.")).toBeTruthy();
    expect((screen.getByLabelText("Código de 4 dígitos") as HTMLInputElement).disabled).toBe(true);
  });

  it("CUS_1_too_many_requests_shows_the_waiting_time", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/code/request": problem(429, "AUTH_TOO_MANY_REQUESTS", { retryAfterSeconds: 600 }) });
    renderPortal("/sign-in", { signedIn: false });
    await requestPhone(user);
    expect(await screen.findByText("Já pediu vários códigos. Pode pedir outro em 10:00.")).toBeTruthy();
  });

  it("AUTH_NO_ACCESS_explains_how_to_get_an_invitation", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/code/request": sent(), "POST /auth/code/verify": problem(403, "AUTH_NO_ACCESS") });
    renderPortal("/sign-in", { signedIn: false });
    await requestPhone(user);
    await user.type(await screen.findByLabelText("Código de 4 dígitos"), "4821");
    expect(await screen.findByText(/não tem acesso ao Portal. Peça ao dono da loja para o convidar/)).toBeTruthy();
  });

  it("keeps the number after a network failure", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/code/request": { status: 0, networkError: true } });
    renderPortal("/sign-in", { signedIn: false });
    await requestPhone(user);
    expect(await screen.findByText(/Sem ligação ao servidor/)).toBeTruthy();
    expect((screen.getByLabelText("Número de telefone") as HTMLInputElement).value).toBe("84 123 4567");
  });

  it("signing out returns to P-01", async () => {
    const user = userEvent.setup();
    api = fakeApi({ "POST /auth/refresh": { status: 200, body: fakeSession(owner) }, "POST /auth/logout": { status: 204 } });
    renderPortal("/");
    await user.click(await screen.findByRole("button", { name: "Terminar sessão" }));
    await waitFor(() => expect(screen.getByRole("heading", { name: "Entrar" })).toBeTruthy());
    expect(localStorage.getItem("rise.refresh")).toBeNull();
  });
});
