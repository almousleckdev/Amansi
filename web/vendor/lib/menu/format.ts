import type { Money } from "./types";

const CURRENCY_LABELS: Record<string, string> = { XOF: "FCFA", USD: "USD" };

export function formatMoney(money: Money): string {
  const label = CURRENCY_LABELS[money.currency] ?? money.currency;
  const decimals = money.currency === "USD" ? 2 : 0;
  const amount = money.amountMinorUnits / 10 ** decimals;
  return `${amount.toLocaleString("fr-FR", { minimumFractionDigits: decimals, maximumFractionDigits: decimals })} ${label}`;
}
