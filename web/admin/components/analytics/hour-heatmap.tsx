"use client";

import { useMemo, useState } from "react";
import type { HourCell } from "@/lib/analytics/hour-cell";
import { formatNumber } from "@/lib/analytics/format";

const WEEKDAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
const HOURS = Array.from({ length: 24 }, (_, hour) => hour);
const LEVELS = [0, 18, 36, 60, 86];

function hourLabel(hour: number): string {
  return `${String(hour).padStart(2, "0")}:00`;
}

export function busiestSlot(cells: HourCell[]): HourCell | null {
  return cells.reduce<HourCell | null>((best, cell) => (best === null || cell.orders > best.orders ? cell : best), null);
}

export function intensityLevel(orders: number, peak: number): number {
  if (orders <= 0 || peak <= 0) return 0;
  return Math.min(LEVELS.length - 1, Math.ceil((orders / peak) * (LEVELS.length - 1)));
}

export function describeSlot(cell: { weekday: number; hour: number; orders: number }): string {
  const noun = cell.orders === 1 ? "order" : "orders";
  return `${WEEKDAYS[cell.weekday - 1]} ${hourLabel(cell.hour)}: ${formatNumber(cell.orders)} ${noun}`;
}

export function HourHeatmap({ cells }: { cells: HourCell[] }) {
  const [focus, setFocus] = useState<string | null>(null);
  const { grid, peak } = useMemo(() => {
    const lookup = new Map<string, number>();
    let max = 0;
    for (const cell of cells) {
      lookup.set(`${cell.weekday}-${cell.hour}`, cell.orders);
      max = Math.max(max, cell.orders);
    }
    return { grid: lookup, peak: max };
  }, [cells]);

  return (
    <div className="flex flex-col gap-3">
      <p className="h-4 text-xs text-muted-foreground" aria-live="polite">
        {focus ?? "Hover a square to see the orders for that hour."}
      </p>
      <div className="overflow-x-auto pb-1">
        <div className="grid max-w-5xl min-w-[640px] gap-[3px]" style={{ gridTemplateColumns: "3rem repeat(24, minmax(0, 1fr))" }}>
          <span aria-hidden />
          {HOURS.map((hour) => (
            <span key={hour} className="text-center text-[10px] text-muted-foreground tabular-nums">
              {hour % 3 === 0 ? String(hour).padStart(2, "0") : ""}
            </span>
          ))}
          {WEEKDAYS.map((name, index) => {
            const weekday = index + 1;
            return (
              <div key={name} className="contents">
                <span className="pr-2 text-right text-xs text-muted-foreground">{name.slice(0, 3)}</span>
                {HOURS.map((hour) => {
                  const orders = grid.get(`${weekday}-${hour}`) ?? 0;
                  const level = intensityLevel(orders, peak);
                  const description = describeSlot({ weekday, hour, orders });
                  return (
                    <span
                      key={hour}
                      role="img"
                      aria-label={description}
                      data-level={level}
                      onMouseEnter={() => setFocus(description)}
                      onMouseLeave={() => setFocus(null)}
                      className="aspect-square rounded-[3px] bg-muted"
                      style={
                        level === 0
                          ? undefined
                          : { background: `color-mix(in oklab, var(--viz-1) ${LEVELS[level]}%, var(--card))` }
                      }
                    />
                  );
                })}
              </div>
            );
          })}
        </div>
      </div>
      <div className="flex items-center gap-2 text-xs text-muted-foreground" aria-hidden>
        <span>Fewer</span>
        {LEVELS.map((level, index) => (
          <span
            key={level}
            className="size-3 rounded-[3px] bg-muted"
            style={index === 0 ? undefined : { background: `color-mix(in oklab, var(--viz-1) ${level}%, var(--card))` }}
          />
        ))}
        <span>More orders</span>
      </div>
    </div>
  );
}
