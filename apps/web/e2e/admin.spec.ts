import { expect, test, type Page } from "@playwright/test";

import { me, mockApi, problem, session, shot, signedIn } from "./mock";

const challenge = {
  status: 200,
  body: { challengeId: "0190a3c4-0000-7000-8000-0000000000c1", sentTo: "a***@rise.co.mz", codeLength: 6, expiresInSeconds: 300 },
};

const staff = [
  { id: "0190a3c4-0000-7000-8000-000000000001", email: "ana.machava@rise.co.mz", firstName: "Ana", lastName: "Machava", role: "platform-admin", status: "active", lastSignInAt: "2026-12-01T09:12:00Z", version: 4 },
  { id: "0190a3c4-0000-7000-8000-000000000002", email: "carlos.nhantumbo@rise.co.mz", firstName: "Carlos", lastName: "Nhantumbo", role: "operations-agent", status: "active", lastSignInAt: "2026-12-01T07:48:00Z", version: 2 },
  { id: "0190a3c4-0000-7000-8000-000000000003", email: "fatima.sitoe@rise.co.mz", firstName: "Fátima", lastName: "Sitoe", role: "finance-officer", status: "active", lastSignInAt: "2026-11-30T16:20:00Z", version: 7 },
  { id: "0190a3c4-0000-7000-8000-000000000004", email: "jose.mabunda@rise.co.mz", firstName: "José", lastName: "Mabunda", role: "operations-agent", status: "locked", lastSignInAt: "2026-11-29T11:03:00Z", version: 3 },
  { id: "0190a3c4-0000-7000-8000-000000000005", email: "lucia.cossa@rise.co.mz", firstName: "Lúcia", lastName: "Cossa", role: "operations-agent", status: "invited", version: 1 },
  { id: "0190a3c4-0000-7000-8000-000000000006", email: "paulo.matsinhe@rise.co.mz", firstName: "Paulo", lastName: "Matsinhe", role: "finance-officer", status: "deactivated", lastSignInAt: "2026-10-14T13:40:00Z", version: 9 },
];
const page1 = { status: 200, body: { items: staff, page: 0, size: 20, total: staff.length } };

async function openStaff(page: Page, list: Parameters<typeof mockApi>[1][string] = page1, user = me()) {
  await signedIn(page, "sessionStorage");
  await mockApi(page, {
    "POST /auth/refresh": session(user),
    "GET /admin/staff": list,
    "PATCH /admin/staff/0190a3c4-0000-7000-8000-000000000002": problem(409, "CONFLICT_VERSION"),
  });
  await page.goto("/staff");
}

test.describe("A-01 sign in", () => {
  test("email and password", async ({ page }) => {
    await mockApi(page, {});
    await page.goto("/sign-in");
    await expect(page.getByRole("heading", { name: "Entrar" })).toBeVisible();
    await shot(page, "admin/a01_sign_in");
  });

  test("wrong password", async ({ page }) => {
    await mockApi(page, { "POST /auth/staff/login": problem(401, "AUTH_BAD_CREDENTIALS", { detail: "Email ou palavra-passe errados. Restam 3 tentativas." }) });
    await page.goto("/sign-in");
    await page.getByLabel("Email de trabalho").fill("ana.machava@rise.co.mz");
    await page.getByLabel("Palavra-passe", { exact: true }).fill("palavra errada");
    await page.getByRole("button", { name: "Continuar" }).click();
    await expect(page.getByText("Restam 3 tentativas")).toBeVisible();
    await shot(page, "admin/a01_wrong_password");
  });

  test("locked after 5 wrong passwords", async ({ page }) => {
    await mockApi(page, { "POST /auth/staff/login": problem(423, "AUTH_ACCOUNT_LOCKED", { retryAfterSeconds: 840 }) });
    await page.goto("/sign-in");
    await page.getByLabel("Email de trabalho").fill("ana.machava@rise.co.mz");
    await page.getByLabel("Palavra-passe", { exact: true }).fill("palavra errada");
    await page.getByRole("button", { name: "Continuar" }).click();
    await expect(page.getByText(/Conta bloqueada/)).toBeVisible();
    await shot(page, "admin/a01_locked");
  });

  test("emailed code", async ({ page }) => {
    await mockApi(page, {
      "POST /auth/staff/login": challenge,
      "POST /auth/staff/verify": problem(400, "AUTH_CODE_INVALID", { attemptsLeft: 2 }),
    });
    await page.goto("/sign-in");
    await page.getByLabel("Email de trabalho").fill("ana.machava@rise.co.mz");
    await page.getByLabel("Palavra-passe", { exact: true }).fill("uma frase longa e secreta");
    await page.getByRole("button", { name: "Continuar" }).click();
    await expect(page.getByRole("heading", { name: "Confirme que é você" })).toBeVisible();
    await shot(page, "admin/a01_code");
    await page.getByLabel("Código de 6 dígitos").fill("123456");
    await expect(page.getByText("Código errado. Tem mais 2 tentativas.")).toBeVisible();
    await shot(page, "admin/a01_code_wrong");
  });

  test("offline", async ({ page }) => {
    await mockApi(page, { "POST /auth/staff/login": "offline" });
    await page.goto("/sign-in");
    await page.getByLabel("Email de trabalho").fill("ana.machava@rise.co.mz");
    await page.getByLabel("Palavra-passe", { exact: true }).fill("uma frase longa e secreta");
    await page.getByRole("button", { name: "Continuar" }).click();
    await expect(page.getByText(/Sem ligação ao servidor/)).toBeVisible();
    await shot(page, "admin/a01_offline");
  });

  test("reset password", async ({ page }) => {
    await mockApi(page, { "POST /auth/staff/password-reset": { status: 202 } });
    await page.goto("/reset-password");
    await page.getByLabel("Email de trabalho").fill("ana.machava@rise.co.mz");
    await shot(page, "admin/a01_reset");
    await page.getByRole("button", { name: "Enviar link" }).click();
    await expect(page.getByText(/enviámos um link/)).toBeVisible();
    await shot(page, "admin/a01_reset_sent");
  });

  test("set password from the email link", async ({ page }) => {
    await mockApi(page, { "POST /auth/staff/password": problem(400, "AUTH_LINK_INVALID") });
    await page.goto("/set-password?token=abc");
    await page.getByRole("button", { name: "Guardar palavra-passe" }).click();
    await shot(page, "admin/a01_set_password_errors");
    await page.getByLabel("Palavra-passe nova").fill("o meu cajueiro tem flores");
    await page.getByLabel("Repita a palavra-passe").fill("o meu cajueiro tem flores");
    await page.getByRole("button", { name: "Guardar palavra-passe" }).click();
    await expect(page.getByText(/Este link já não é válido/)).toBeVisible();
    await shot(page, "admin/a01_set_password_link_invalid");
  });

  test("signed out after inactivity", async ({ page }) => {
    await page.clock.install();
    await openStaff(page);
    await expect(page.getByRole("heading", { name: "Equipa e funções" })).toBeVisible();
    await page.clock.runFor(28 * 60_000 + 5_000);
    await expect(page.getByRole("dialog")).toBeVisible();
    await shot(page, "admin/a01_inactivity_warning");
  });
});

test.describe("A-23 staff and roles", () => {
  test("list", async ({ page }) => {
    await openStaff(page);
    await expect(page.getByText("Carlos Nhantumbo")).toBeVisible();
    await shot(page, "admin/a23_staff_list");
  });

  test("loading", async ({ page }) => {
    await openStaff(page, "hang");
    await expect(page.getByRole("heading", { name: "Equipa e funções" })).toBeVisible();
    await shot(page, "admin/a23_loading");
  });

  test("error", async ({ page }) => {
    await openStaff(page, problem(500, "INTERNAL"));
    await expect(page.getByText("Não foi possível carregar a equipa", { exact: false })).toBeVisible({ timeout: 10_000 });
    await shot(page, "admin/a23_error");
  });

  test("no results", async ({ page }) => {
    await openStaff(page, (_r, _b, url) =>
      url.searchParams.get("q") ? { status: 200, body: { items: [], page: 0, size: 20, total: 0 } } : page1,
    );
    await page.getByLabel("Procurar por nome ou email").fill("zacarias");
    await expect(page.getByText("Ninguém corresponde")).toBeVisible();
    await shot(page, "admin/a23_no_results");
  });

  test("only me: empty state", async ({ page }) => {
    await openStaff(page, { status: 200, body: { items: [staff[0]], page: 0, size: 20, total: 1 } });
    await expect(page.getByText("Ainda não há mais ninguém na equipa")).toBeVisible();
    await shot(page, "admin/a23_empty");
  });

  test("invite dialog", async ({ page }) => {
    await openStaff(page);
    await page.getByRole("button", { name: "Convidar" }).first().click();
    await page.getByRole("button", { name: "Enviar convite" }).click();
    await expect(page.getByText("Escreva o email de trabalho.")).toBeVisible();
    await shot(page, "admin/a23_invite_errors");
  });

  test("row actions and own row", async ({ page }) => {
    await openStaff(page);
    await page.getByRole("button", { name: "Ações para Carlos Nhantumbo" }).click();
    await shot(page, "admin/a23_row_menu");
  });

  test("change role dialog and conflict", async ({ page }) => {
    await openStaff(page);
    await page.getByRole("button", { name: "Ações para Carlos Nhantumbo" }).click();
    await page.getByRole("menuitem", { name: "Mudar função" }).click();
    await page.getByLabel("Motivo").fill("Passa a coordenar os pagamentos");
    await shot(page, "admin/a23_change_role");
    await page.getByRole("button", { name: "Mudar função" }).click();
    await expect(page.getByText(/Outra pessoa alterou este registo/)).toBeVisible();
    await shot(page, "admin/a23_conflict");
  });

  test("deactivate dialog", async ({ page }) => {
    await openStaff(page);
    await page.getByRole("button", { name: "Ações para Fátima Sitoe" }).click();
    await page.getByRole("menuitem", { name: "Desativar" }).click();
    await page.getByRole("button", { name: "Desativar" }).click();
    await expect(page.getByText("Escreva o motivo (pelo menos 3 caracteres).")).toBeVisible();
    await shot(page, "admin/a23_deactivate");
  });

  test("no permission", async ({ page }) => {
    await openStaff(page, page1, me({ firstName: "Fátima", lastName: "Sitoe", roles: [{ role: "finance-officer" }], permissions: ["AUDIT_VIEW"] }));
    await expect(page.getByText("Sem acesso a este ecrã")).toBeVisible();
    await shot(page, "admin/a23_no_permission");
  });

  test("home for a role without screens yet", async ({ page }) => {
    await signedIn(page, "sessionStorage");
    await mockApi(page, { "POST /auth/refresh": session(me({ firstName: "Carlos", lastName: "Nhantumbo", roles: [{ role: "operations-agent" }], permissions: ["ORDER_VIEW"] })) });
    await page.goto("/");
    await expect(page.getByText(/chegam nas próximas versões/)).toBeVisible();
    await shot(page, "admin/home_no_screens_yet");
  });
});
