"use client";

import { Area, CartesianGrid, ComposedChart, Line, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { Legend, type LegendItem } from "@/components/analytics/chart-card";
import { formatShortDate } from "@/lib/analytics/period-dates";

export type TrendPoint = { date: string; value: number; previous?: number | null };

type TrendChartProps = {
  points: TrendPoint[];
  valueLabel: string;
  previousLabel?: string;
  formatValue: (value: number) => string;
  formatAxis?: (value: number) => string;
  height?: number;
};

type TooltipContentProps = {
  active?: boolean;
  payload?: { payload: TrendPoint }[];
  valueLabel: string;
  previousLabel: string;
  formatValue: (value: number) => string;
};

function TrendTooltip({ active, payload, valueLabel, previousLabel, formatValue }: TooltipContentProps) {
  if (!active || !payload || payload.length === 0) return null;
  const point = payload[0].payload;
  return (
    <div className="min-w-40 rounded-lg border bg-popover px-3 py-2 text-xs shadow-md">
      <p className="mb-1 font-medium">{formatShortDate(point.date)}</p>
      <p className="flex items-center justify-between gap-4">
        <span className="flex items-center gap-1.5 text-muted-foreground">
          <span aria-hidden className="size-2 rounded-sm bg-viz-1" />
          {valueLabel}
        </span>
        <span className="font-medium tabular-nums">{formatValue(point.value)}</span>
      </p>
      {point.previous !== undefined && point.previous !== null ? (
        <p className="flex items-center justify-between gap-4">
          <span className="text-muted-foreground">{previousLabel}</span>
          <span className="tabular-nums">{formatValue(point.previous)}</span>
        </p>
      ) : null}
    </div>
  );
}

const TARGET_TICKS = 7;

export function evenTicks(points: TrendPoint[]): string[] {
  const step = Math.max(1, Math.ceil(points.length / TARGET_TICKS));
  return points.filter((_, index) => index % step === 0).map((point) => point.date);
}

export function TrendChart({
  points,
  valueLabel,
  previousLabel = "Previous period",
  formatValue,
  formatAxis = formatValue,
  height = 260,
}: TrendChartProps) {
  const hasPrevious = points.some((point) => point.previous !== undefined && point.previous !== null);
  const legend: LegendItem[] = [{ label: valueLabel, color: "var(--viz-1)" }];
  if (hasPrevious) legend.push({ label: previousLabel, color: "var(--viz-previous)", dashed: true });

  return (
    <div className="flex flex-col gap-3">
      <Legend items={legend} />
      <div style={{ height }} role="img" aria-label={`${valueLabel} by day`}>
        <ResponsiveContainer width="100%" height="100%">
          <ComposedChart data={points} margin={{ top: 8, right: 24, bottom: 0, left: 0 }}>
            <defs>
              <linearGradient id="trend-fill" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stopColor="var(--viz-1)" stopOpacity={0.22} />
                <stop offset="100%" stopColor="var(--viz-1)" stopOpacity={0} />
              </linearGradient>
            </defs>
            <CartesianGrid vertical={false} stroke="var(--viz-grid)" />
            <XAxis
              dataKey="date"
              ticks={evenTicks(points)}
              interval={0}
              tickFormatter={formatShortDate}
              tickLine={false}
              axisLine={false}
              tick={{ fontSize: 12, fill: "var(--muted-foreground)" }}
              tickMargin={8}
            />
            <YAxis
              tickFormatter={formatAxis}
              tickLine={false}
              axisLine={false}
              tick={{ fontSize: 12, fill: "var(--muted-foreground)" }}
              width={64}
              allowDecimals={false}
            />
            <Tooltip
              cursor={{ stroke: "var(--viz-previous)", strokeDasharray: "3 3" }}
              content={<TrendTooltip valueLabel={valueLabel} previousLabel={previousLabel} formatValue={formatValue} />}
            />
            {hasPrevious ? (
              <Line
                type="monotone"
                dataKey="previous"
                stroke="var(--viz-previous)"
                strokeWidth={2}
                strokeDasharray="5 4"
                dot={false}
                activeDot={false}
                isAnimationActive={false}
              />
            ) : null}
            <Area
              type="monotone"
              dataKey="value"
              stroke="var(--viz-1)"
              strokeWidth={2}
              fill="url(#trend-fill)"
              dot={false}
              activeDot={{ r: 4, strokeWidth: 2, stroke: "var(--card)" }}
              isAnimationActive={false}
            />
          </ComposedChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
}
