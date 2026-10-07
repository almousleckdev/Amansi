import type { TrendPoint } from "@/components/analytics/trend-chart";
import { describeSlot } from "@/components/analytics/hour-heatmap";
import type { Day } from "./day";
import type { HourCell } from "./hour-cell";

export function trendPoints(current: Day[], previous: Day[] | undefined, pick: (day: Day) => number): TrendPoint[] {
  return current.map((day, index) => ({
    date: day.date,
    value: pick(day),
    previous: previous && previous[index] ? pick(previous[index]) : undefined,
  }));
}

export function sparkValues(days: Day[], pick: (day: Day) => number): number[] {
  return days.map(pick);
}

export function busiestInsight(cells: HourCell[]): string | null {
  const best = cells.reduce<HourCell | null>((top, cell) => (top === null || cell.orders > top.orders ? cell : top), null);
  if (best === null || best.orders === 0) return null;
  return `Your busiest hour was ${describeSlot(best)}.`;
}
