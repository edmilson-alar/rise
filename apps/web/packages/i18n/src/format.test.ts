import { describe, expect, it } from "vitest";

import en from "./locales/en.json";
import pt from "./locales/pt.json";
import { formatDateTime, formatDuration, formatMoney, formatPhone, initI18n } from "./index";

describe("formats", () => {
  it("BR_1 shows phones as +258 84 123 4567", () => {
    expect(formatPhone("+258841234567")).toBe("+258 84 123 4567");
    expect(formatPhone("ana@rise.co.mz")).toBe("ana@rise.co.mz");
  });

  it("shows money from centavos as 1 250,00 MZN", () => {
    expect(formatMoney(125000)).toBe("1 250,00 MZN");
    expect(formatMoney(5)).toBe("0,05 MZN");
  });

  it("shows times in Maputo", () => {
    expect(formatDateTime("2026-12-01T12:05:00Z")).toBe("1 dez 2026, 14:05");
    expect(formatDuration(299)).toBe("4:59");
  });
});

describe("strings", () => {
  it("are Portuguese by default and plural-aware", () => {
    const i18n = initI18n();
    expect(i18n.t("auth.requestCode")).toBe("Receber código");
    expect(i18n.t("auth.codeWrong", { count: 1 })).toBe("Código errado. Tem mais 1 tentativa.");
    expect(i18n.t("auth.codeWrong", { count: 2 })).toBe("Código errado. Tem mais 2 tentativas.");
  });

  it("have the same keys in pt and en", () => {
    const keys = (o: object, prefix = ""): string[] =>
      Object.entries(o).flatMap(([k, v]) => (typeof v === "object" ? keys(v as object, `${prefix}${k}.`) : [`${prefix}${k}`]));
    expect(keys(en).sort()).toEqual(keys(pt).sort());
  });
});
