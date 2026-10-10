import type { Locale } from "@/lib/i18n/locale";

export function formatFcfa(amount: number, locale: Locale): string {
  const grouped = new Intl.NumberFormat(locale === "fr" ? "fr-FR" : "en-US", {
    maximumFractionDigits: 0,
  }).format(amount);
  return `${grouped} FCFA`;
}
