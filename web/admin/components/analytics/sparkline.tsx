"use client";

import { Area, AreaChart, ResponsiveContainer } from "recharts";

type SparklineProps = {
  values: number[];
  label: string;
};

export function Sparkline({ values, label }: SparklineProps) {
  const data = values.map((value, index) => ({ index, value }));
  return (
    <div className="h-9 w-full" role="img" aria-label={label}>
      <ResponsiveContainer width="100%" height="100%">
        <AreaChart data={data} margin={{ top: 2, right: 0, bottom: 0, left: 0 }}>
          <defs>
            <linearGradient id="sparkline-fill" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor="var(--viz-1)" stopOpacity={0.28} />
              <stop offset="100%" stopColor="var(--viz-1)" stopOpacity={0} />
            </linearGradient>
          </defs>
          <Area
            type="monotone"
            dataKey="value"
            stroke="var(--viz-1)"
            strokeWidth={2}
            fill="url(#sparkline-fill)"
            isAnimationActive={false}
          />
        </AreaChart>
      </ResponsiveContainer>
    </div>
  );
}
