import i18next, { type i18n } from "i18next";
import { initReactI18next, useTranslation } from "react-i18next";

import en from "./locales/en.json";
import pt from "./locales/pt.json";

export type Language = "pt" | "en";

/** Starts i18next with Portuguese first (the language of every screen by default). */
export function initI18n(language: Language = "pt"): i18n {
  const instance = i18next.createInstance();
  void instance.use(initReactI18next).init({
    resources: { pt: { translation: pt }, en: { translation: en } },
    lng: language,
    fallbackLng: "pt",
    interpolation: { escapeValue: false },
  });
  return instance;
}

export { useTranslation };
export type { TFunction } from "i18next";
export { I18nextProvider } from "react-i18next";

const nbsp = " ";

/** `+258841234567` → `+258 84 123 4567`; anything else is returned as is. */
export function formatPhone(value: string): string {
  let digits = value.replace(/\D/g, "");
  if (digits.length === 12 && digits.startsWith("258")) digits = digits.slice(3);
  if (digits.length !== 9) return value;
  return `+258 ${digits.slice(0, 2)} ${digits.slice(2, 5)} ${digits.slice(5)}`;
}

/** Centavos → `1 250,00 MZN` (non-breaking spaces). */
export function formatMoney(cents: number): string {
  const negative = cents < 0;
  const abs = Math.abs(Math.trunc(cents));
  const whole = String(Math.floor(abs / 100)).replace(/\B(?=(\d{3})+(?!\d))/g, nbsp);
  const fraction = String(abs % 100).padStart(2, "0");
  return `${negative ? "-" : ""}${whole},${fraction}${nbsp}MZN`;
}

const monthsPt = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];
const monthsEn = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

/** Africa/Maputo is UTC+2 all year. */
function maputo(iso: string | Date): Date {
  const t = typeof iso === "string" ? new Date(iso) : iso;
  return new Date(t.getTime() + 2 * 3600 * 1000);
}

/** `1 dez 2026, 14:05` in Maputo time. */
export function formatDateTime(iso: string | Date, language: Language = "pt"): string {
  const t = maputo(iso);
  const months = language === "en" ? monthsEn : monthsPt;
  const hh = String(t.getUTCHours()).padStart(2, "0");
  const mm = String(t.getUTCMinutes()).padStart(2, "0");
  return `${t.getUTCDate()} ${months[t.getUTCMonth()]} ${t.getUTCFullYear()}, ${hh}:${mm}`;
}

/** `4:59`. */
export function formatDuration(seconds: number): string {
  const s = Math.max(0, Math.round(seconds));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
}
