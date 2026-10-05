export type Period = { from: string; to: string };

export type PeriodPreset = "7d" | "30d" | "90d" | "month" | "custom";

export const PERIOD_PRESETS: { id: Exclude<PeriodPreset, "custom">; label: string }[] = [
  { id: "7d", label: "7 days" },
  { id: "30d", label: "30 days" },
  { id: "90d", label: "90 days" },
  { id: "month", label: "This month" },
];

export const MAX_PERIOD_DAYS = 366;

const DAY_MS = 86_400_000;

function toIsoDate(date: Date): string {
  return date.toISOString().slice(0, 10);
}

function parseIsoDate(value: string): Date {
  return new Date(`${value}T00:00:00Z`);
}

export function todayIso(now: Date = new Date()): string {
  return toIsoDate(now);
}

export function addDays(value: string, days: number): string {
  return toIsoDate(new Date(parseIsoDate(value).getTime() + days * DAY_MS));
}

export function periodDays(period: Period): number {
  return Math.round((parseIsoDate(period.to).getTime() - parseIsoDate(period.from).getTime()) / DAY_MS) + 1;
}

export function presetPeriod(preset: Exclude<PeriodPreset, "custom">, now: Date = new Date()): Period {
  const today = todayIso(now);
  switch (preset) {
    case "7d":
      return { from: addDays(today, -6), to: today };
    case "30d":
      return { from: addDays(today, -29), to: today };
    case "90d":
      return { from: addDays(today, -89), to: today };
    case "month":
      return { from: `${today.slice(0, 8)}01`, to: today };
  }
}

export function previousPeriod(period: Period): Period {
  const days = periodDays(period);
  return { from: addDays(period.from, -days), to: addDays(period.from, -1) };
}

export function isValidPeriod(period: Period): boolean {
  const days = periodDays(period);
  return Number.isFinite(days) && days >= 1 && days <= MAX_PERIOD_DAYS;
}

export function matchingPreset(period: Period, now: Date = new Date()): PeriodPreset {
  const found = PERIOD_PRESETS.find((preset) => {
    const candidate = presetPeriod(preset.id, now);
    return candidate.from === period.from && candidate.to === period.to;
  });
  return found ? found.id : "custom";
}

const SHORT_DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", timeZone: "UTC" });
const LONG_DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function formatShortDate(value: string): string {
  return SHORT_DATE.format(parseIsoDate(value));
}

export function formatPeriod(period: Period): string {
  const sameYear = period.from.slice(0, 4) === period.to.slice(0, 4);
  if (period.from === period.to) return LONG_DATE.format(parseIsoDate(period.to));
  return `${sameYear ? SHORT_DATE.format(parseIsoDate(period.from)) : LONG_DATE.format(parseIsoDate(period.from))} – ${LONG_DATE.format(parseIsoDate(period.to))}`;
}

export function periodQuery(period: Period): string {
  return `from=${period.from}&to=${period.to}`;
}
