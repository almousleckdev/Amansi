const FRANC = "FCFA";

function plainSpaces(value: string): string {
  return value.replace(/[  ]/g, " ");
}

export function formatNumber(value: number): string {
  return plainSpaces(new Intl.NumberFormat("fr-FR", { maximumFractionDigits: 0 }).format(value));
}

export function formatDecimal(value: number, digits = 1): string {
  return plainSpaces(new Intl.NumberFormat("fr-FR", { minimumFractionDigits: digits, maximumFractionDigits: digits }).format(value));
}

export function formatFranc(value: number): string {
  return `${formatNumber(value)} ${FRANC}`;
}

export function formatAxisFranc(value: number): string {
  const absolute = Math.abs(value);
  if (absolute >= 1_000_000) return `${formatDecimal(value / 1_000_000, 1)} M`;
  if (absolute >= 1_000) return `${formatNumber(Math.round(value / 1_000))} k`;
  return formatNumber(value);
}

export function formatPercent(ratio: number, digits = 0): string {
  return `${formatDecimal(ratio * 100, digits)}%`;
}

export type Delta = { kind: "up" | "down" | "flat" | "new"; percent: number };

export function deltaBetween(current: number, previous: number): Delta | null {
  if (current === 0 && previous === 0) return null;
  if (previous === 0) return { kind: "new", percent: 0 };
  const percent = ((current - previous) / previous) * 100;
  if (Math.abs(percent) < 0.5) return { kind: "flat", percent: 0 };
  return { kind: percent > 0 ? "up" : "down", percent: Math.abs(percent) };
}

export function formatDelta(delta: Delta): string {
  if (delta.kind === "new") return "New";
  if (delta.kind === "flat") return "No change";
  return `${formatDecimal(delta.percent, delta.percent < 10 ? 1 : 0)}%`;
}

export function formatOrders(orders: number): string {
  return `${formatNumber(orders)} ${orders === 1 ? "order" : "orders"}`;
}
