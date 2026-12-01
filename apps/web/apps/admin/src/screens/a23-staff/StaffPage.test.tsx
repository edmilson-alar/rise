import { fakeApi, fakeMe, fakeSession, problem, type FakeApi } from "@rise/auth/testing";
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it } from "vitest";

import { renderAdmin } from "../../test-utils";

const me = fakeMe();
const carlos = {
  id: "0190a3c4-0000-7000-8000-000000000002",
  email: "carlos@rise.co.mz",
  firstName: "Carlos",
  lastName: "Nhantumbo",
  role: "operations-agent",
  status: "active",
  version: 2,
};
const ana = { id: me.id, email: me.email, firstName: "Ana", lastName: "Machava", role: "platform-admin", status: "active", version: 4 };
const list = (items: unknown[]) => ({ status: 200, body: { items, page: 0, size: 20, total: items.length } });

let api: FakeApi;
afterEach(() => api?.restore());

function start(routes: Parameters<typeof fakeApi>[0] = {}, user = me) {
  api = fakeApi({ "POST /auth/refresh": { status: 200, body: fakeSession(user) }, "GET /admin/staff": list([ana, carlos]), ...routes });
  return renderAdmin("/staff");
}

describe("A-23 Staff and roles", () => {
  it("A_23_lists_staff_with_role_and_status_in_words", async () => {
    start();
    expect(await screen.findByText("Carlos Nhantumbo")).toBeTruthy();
    const row = screen.getByText("Carlos Nhantumbo").closest("tr")!;
    expect(within(row).getByText("Agente de operações")).toBeTruthy();
    expect(within(row).getByText("Ativo")).toBeTruthy();
    expect(screen.getByText("2 pessoas")).toBeTruthy();
  });

  it("A_23_cannot_change_own_role", async () => {
    start();
    await screen.findByText("Carlos Nhantumbo");
    const own = screen.getByRole("button", { name: "Não pode alterar a sua própria conta." });
    expect((own as HTMLButtonElement).disabled).toBe(true);
    expect((screen.getByRole("button", { name: "Ações para Carlos Nhantumbo" }) as HTMLButtonElement).disabled).toBe(false);
  });

  it("A_23_change_role_needs_a_reason_and_sends_the_version_read", async () => {
    const user = userEvent.setup();
    start({
      "PATCH /admin/staff/0190a3c4-0000-7000-8000-000000000002": ({ body }) => ({
        status: 200,
        body: { ...carlos, role: (body as { role: string }).role, version: 3 },
      }),
    });
    await user.click(await screen.findByRole("button", { name: "Ações para Carlos Nhantumbo" }));
    await user.click(await screen.findByRole("menuitem", { name: "Mudar função" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "Mudar função" }));
    expect(await within(dialog).findByText("Escreva o motivo (pelo menos 3 caracteres).")).toBeTruthy();
    await user.type(within(dialog).getByLabelText("Motivo"), "Passa às finanças");
    await user.click(within(dialog).getByRole("button", { name: "Mudar função" }));
    await waitFor(() => expect(api.calls.some((c) => c.method === "PATCH")).toBe(true));
    const patch = api.calls.find((c) => c.method === "PATCH")!;
    expect(patch.body).toMatchObject({ role: "operations-agent", reason: "Passa às finanças", version: 2 });
    expect(await screen.findByText("Carlos Nhantumbo é agora Agente de operações.")).toBeTruthy();
  });

  it("A_23_deactivate_reports_a_version_conflict_and_reloads", async () => {
    const user = userEvent.setup();
    start({ "PATCH /admin/staff/0190a3c4-0000-7000-8000-000000000002": problem(409, "CONFLICT_VERSION") });
    await user.click(await screen.findByRole("button", { name: "Ações para Carlos Nhantumbo" }));
    await user.click(await screen.findByRole("menuitem", { name: "Desativar" }));
    const dialog = await screen.findByRole("dialog");
    await user.type(within(dialog).getByLabelText("Motivo"), "Saiu da empresa");
    await user.click(within(dialog).getByRole("button", { name: "Desativar" }));
    expect(await within(dialog).findByText(/Outra pessoa alterou este registo/)).toBeTruthy();
    const patch = api.calls.find((c) => c.method === "PATCH")!;
    expect(patch.body).toMatchObject({ active: false, version: 2 });
    await waitFor(() => expect(api.calls.filter((c) => c.path === "/admin/staff").length).toBeGreaterThan(1));
  });

  it("A_23_invite_validates_and_shows_a_taken_email", async () => {
    const user = userEvent.setup();
    start({ "POST /admin/staff": problem(409, "STAFF_EMAIL_TAKEN", { detail: "Já existe alguém da equipa com este email." }) });
    await user.click(await screen.findByRole("button", { name: "Convidar" }));
    const dialog = await screen.findByRole("dialog");
    await user.click(within(dialog).getByRole("button", { name: "Enviar convite" }));
    expect(await within(dialog).findByText("Escreva o email de trabalho.")).toBeTruthy();
    await user.type(within(dialog).getByLabelText("Email de trabalho"), "carlos@rise.co.mz");
    await user.type(within(dialog).getByLabelText("Primeiro nome"), "Carlos");
    await user.click(within(dialog).getByRole("button", { name: "Enviar convite" }));
    expect(await within(dialog).findByText("Já existe alguém da equipa com este email.")).toBeTruthy();
  });

  it("A_23_error_state_offers_try_again", async () => {
    const user = userEvent.setup();
    let fail = true;
    start({ "GET /admin/staff": () => (fail ? problem(500, "INTERNAL") : list([ana, carlos])) });
    expect(await screen.findByText(/Não foi possível carregar a equipa/, {}, { timeout: 4000 })).toBeTruthy();
    fail = false;
    await user.click(screen.getByRole("button", { name: "Tentar de novo" }));
    expect(await screen.findByText("Carlos Nhantumbo")).toBeTruthy();
  });

  it("A_23_search_without_results_offers_to_clear", async () => {
    const user = userEvent.setup();
    start({ "GET /admin/staff": ({ query }) => (query.get("q") ? list([]) : list([ana, carlos])) });
    await screen.findByText("Carlos Nhantumbo");
    await user.type(screen.getByLabelText("Procurar por nome ou email"), "zacarias");
    expect(await screen.findByText("Ninguém corresponde a «zacarias».")).toBeTruthy();
    await user.click(screen.getByRole("button", { name: "Limpar pesquisa" }));
    expect(await screen.findByText("Carlos Nhantumbo")).toBeTruthy();
  });

  it("A_23_is_platform_admin_only", async () => {
    start({}, fakeMe({ roles: [{ role: "finance-officer" }], permissions: ["AUDIT_VIEW"] }));
    expect(await screen.findByText("Sem acesso a este ecrã")).toBeTruthy();
    expect(screen.queryByText("Equipa e funções")).toBeNull();
    expect(api.calls.some((c) => c.path === "/admin/staff")).toBe(false);
  });
});
