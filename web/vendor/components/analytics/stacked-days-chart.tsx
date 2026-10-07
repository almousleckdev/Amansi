"use client";

import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { Legend } from "@/components/analytics/chart-card";
import { formatShortDate } from "@/lib/analytics/period-dates";
import type { CustomerDay } from "@/lib/analytics/customer-day";

type TooltipProps = {
  active?: boolean;
  payload?: { payload: CustomerDay }[];
};

function DayTooltip({ active, payload }: TooltipProps) {
  if (!active || !payload || payload.length === 0) return null;
  const day = payload[0].payload;
  return (
    <div className="min-w-40 rounded-lg border bg-popover px-3 py-2 text-xs shadow-md">
      <p className="mb-1 font-medium">{formatShortDate(day.date)}</p>
      <p className="flex items-center justify-between gap-4">
        <span className="flex items-center gap-1.5 text-muted-foreground">
          <span aria-hidden className="size-2 rounded-sm bg-viz-1" />
          New
        </span>
        <span className="font-medium tabular-nums">{day.newCustomers}</span>
      </p>
      <p className="flex items-center justify-between gap-4">
        <span className="flex items-center gap-1.5 text-muted-foreground">
          <span aria-hidden className="size-2 rounded-sm bg-viz-2" />
          Returning
        </span>
        <span className="font-medium tabular-nums">{day.returningCustomers}</span>
      </p>
    </div>
  );
}

function evenTicks(days: CustomerDay[]): string[] {
  const step = Math.max(1, Math.ceil(days.length / 7));
  return days.filter((_, index) => index % step === 0).map((day) => day.date);
}

export function StackedDaysChart({ days, height = 260 }: { days: CustomerDay[]; height?: number }) {
  return (
    <div className="flex flex-col gap-3">
      <Legend
        items={[
          { label: "New customers", color: "var(--viz-1)" },
          { label: "Returning customers", color: "var(--viz-2)" },
        ]}
      />
      <div style={{ height }} role="img" aria-label="New and returning customers by day">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart data={days} margin={{ top: 8, right: 24, bottom: 0, left: 0 }} barCategoryGap="22%">
            <CartesianGrid vertical={false} stroke="var(--viz-grid)" />
            <XAxis
              dataKey="date"
              ticks={evenTicks(days)}
              interval={0}
              tickFormatter={formatShortDate}
              tickLine={false}
              axisLine={false}
              tick={{ fontSize: 12, fill: "var(--muted-foreground)" }}
              tickMargin={8}
            />
            <YAxis
              tickLine={false}
              axisLine={false}
              tick={{ fontSize: 12, fill: "var(--muted-foreground)" }}
              width={32}
              allowDecimals={false}
            />
            <Tooltip cursor={{ fill: "var(--muted)", opacity: 0.5 }} content={<DayTooltip />} />
            <Bar dataKey="newCustomers" stackId="customers" fill="var(--viz-1)" stroke="var(--card)" strokeWidth={2} isAnimationActive={false} />
            <Bar
              dataKey="returningCustomers"
              stackId="customers"
              fill="var(--viz-2)"
              stroke="var(--card)"
              strokeWidth={2}
              radius={[4, 4, 0, 0]}
              isAnimationActive={false}
            />
          </BarChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}
