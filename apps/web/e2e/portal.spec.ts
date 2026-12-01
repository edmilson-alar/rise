import { expect, test, type Page } from "@playwright/test";

import { me, mockApi, problem, session, shot, signedIn } from "./mock";

const owner = me({
  firstName: "Helena",
  lastName: "Tembe",
  email: "helena@padariatembe.co.mz",
  phone: "+258840000001",
  roles: [{ role: "merchant-owner", merchantId: "0190a3c4-0000-7000-8000-0000000000m1" }],
  permissions: ["STORE_VIEW"],
});

const sent = (channel = "whatsapp", target = "+258841234567") => ({
  status: 202,
  body: { target, channel, codeLength: 4, expiresInSeconds: 300, resendAfterSeconds: 30 },
});

async function toCode(page: Page, verify: Parameters<typeof mockApi>[1][string]) {
  await mockApi(page, { "POST /auth/code/request": sent(), "POST /auth/code/verify": verify });
  await page.goto("/sign-in");
  await page.getByLabel("Número de telefone").fill("841234567");
  await page.getByRole("button", { name: "Receber código" }).click();
  await expect(page.getByRole("heading", { name: "Introduza o código" })).toBeVisible();
}

test.describe("P-01 sign in", () => {
  test("phone", async ({ page }) => {
    await mockApi(page, {});
    await page.goto("/sign-in");
    await page.getByLabel("Número de telefone").fill("841234567");
    await shot(page, "portal/p01_phone");
  });

  test("email", async ({ page }) => {
    await mockApi(page, {});
    await page.goto("/sign-in");
    await page.getByRole("radio", { name: "Email" }).click();
    await page.getByLabel("Email").fill("helena@padariatembe.co.mz");
    await shot(page, "portal/p01_email");
  });

  test("invalid number", async ({ page }) => {
    await mockApi(page, {
      "POST /auth/code/request": problem(400, "AUTH_INVALID_PHONE", {
        detail: "Este número não é válido. Use um celular de Moçambique: 9 dígitos a começar por 84, 85, 86 ou 87.",
      }),
    });
    await page.goto("/sign-in");
    await page.getByLabel("Número de telefone").fill("821234567");
    await page.getByRole("button", { name: "Receber código" }).click();
    await expect(page.getByText(/Este número não é válido/)).toBeVisible();
    await shot(page, "portal/p01_invalid_number");
  });

  test("offline", async ({ page }) => {
    await mockApi(page, { "POST /auth/code/request": "offline" });
    await page.goto("/sign-in");
    await page.getByLabel("Número de telefone").fill("841234567");
    await page.getByRole("button", { name: "Receber código" }).click();
    await expect(page.getByText(/Sem ligação ao servidor/)).toBeVisible();
    await shot(page, "portal/p01_offline");
  });

  test("code and wrong code", async ({ page }) => {
    await toCode(page, problem(400, "AUTH_CODE_INVALID", { attemptsLeft: 2 }));
    await shot(page, "portal/p01_code");
    await page.getByLabel("Código de 4 dígitos").fill("1111");
    await expect(page.getByText("Código errado. Tem mais 2 tentativas.")).toBeVisible();
    await shot(page, "portal/p01_code_wrong");
  });

  test("locked", async ({ page }) => {
    await toCode(page, problem(423, "AUTH_CODE_LOCKED", { retryAfterSeconds: 300 }));
    await page.getByLabel("Código de 4 dígitos").fill("3333");
    await expect(page.getByText(/Demasiadas tentativas erradas/)).toBeVisible();
    await shot(page, "portal/p01_locked");
  });

  test("no access", async ({ page }) => {
    await toCode(page, problem(403, "AUTH_NO_ACCESS"));
    await page.getByLabel("Código de 4 dígitos").fill("4821");
    await expect(page.getByText(/não tem acesso ao Portal/)).toBeVisible();
    await shot(page, "portal/p01_no_access");
  });
});

test("Portal home: shell and empty dashboard", async ({ page }) => {
  await signedIn(page, "localStorage");
  await mockApi(page, { "POST /auth/refresh": session(owner) });
  await page.goto("/");
  await expect(page.getByText("Ainda não há pedidos")).toBeVisible();
  await shot(page, "portal/home_empty");
});
