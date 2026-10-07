"use client";

import { Copy } from "lucide-react";
import { Button } from "@/components/ui/button";
import { DAY_LABELS, closesNextDay } from "@/lib/validation/registration-schema";
import { type DayHours } from "@/lib/validation/day-hours";
import { cn } from "@/lib/utils";

const TIME_INPUT_CLASS =
  "h-9 rounded-lg border border-input bg-transparent px-2 text-sm outline-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 disabled:opacity-40";

export function OpeningHoursEditor({
  value,
  onChange,
  errors,
}: {
  value: DayHours[];
  onChange: (value: DayHours[]) => void;
  errors?: (string | undefined)[];
}) {
  function update(index: number, patch: Partial<DayHours>) {
    onChange(value.map((day, position) => (position === index ? { ...day, ...patch } : day)));
  }

  function applyFirstOpenDayToAll() {
    const source = value.find((day) => day.isOpen);
    if (!source) return;
    onChange(value.map((day) => ({ ...day, isOpen: true, opensAt: source.opensAt, closesAt: source.closesAt })));
  }

  return (
    <div className="flex flex-col gap-2 rounded-lg border p-3">
      <div className="flex items-center justify-between">
        <p className="text-sm font-medium">Opening hours</p>
        <Button type="button" variant="ghost" size="sm" className="gap-1.5" onClick={applyFirstOpenDayToAll}>
          <Copy className="size-3.5" />
          Apply first open day to all
        </Button>
      </div>
      <div className="flex flex-col divide-y">
        {value.map((day, index) => (
          <div key={day.day} className="flex flex-wrap items-center gap-3 py-2">
            <button
              type="button"
              role="switch"
              aria-checked={day.isOpen}
              aria-label={`${DAY_LABELS[day.day]} open`}
              onClick={() => update(index, { isOpen: !day.isOpen })}
              className={cn(
                "relative h-5 w-9 shrink-0 rounded-full transition-colors",
                day.isOpen ? "bg-primary" : "bg-muted-foreground/30",
              )}
            >
              <span
                className={cn(
                  "absolute top-0.5 left-0.5 size-4 rounded-full bg-background transition-transform",
                  day.isOpen && "translate-x-4",
                )}
              />
            </button>
            <span className="w-24 text-sm">{DAY_LABELS[day.day]}</span>
            {day.isOpen ? (
              <div className="flex items-center gap-2">
                <input
                  type="time"
                  value={day.opensAt}
                  onChange={(event) => update(index, { opensAt: event.target.value })}
                  className={TIME_INPUT_CLASS}
                  aria-label={`${DAY_LABELS[day.day]} opening time`}
                />
                <span className="text-sm text-muted-foreground">to</span>
                <input
                  type="time"
                  value={day.closesAt}
                  onChange={(event) => update(index, { closesAt: event.target.value })}
                  className={TIME_INPUT_CLASS}
                  aria-label={`${DAY_LABELS[day.day]} closing time`}
                />
                {closesNextDay(day.opensAt, day.closesAt) ? (
                  <span className="text-xs text-muted-foreground">next day</span>
                ) : null}
              </div>
            ) : (
              <span className="text-sm text-muted-foreground">Closed</span>
            )}
            {errors?.[index] ? <p className="w-full text-xs text-destructive">{errors[index]}</p> : null}
          </div>
        ))}
      </div>
    </div>
  );
}
