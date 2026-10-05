import { formatPercent } from "@/lib/analytics/format";

export type CompositionSegment = {
  key: string;
  label: string;
  value: number;
  valueLabel: string;
  color: string;
};

export function CompositionBar({ segments, emptyMessage }: { segments: CompositionSegment[]; emptyMessage: string }) {
  const total = segments.reduce((sum, segment) => sum + segment.value, 0);
  if (total <= 0) {
    return <p className="py-4 text-sm text-muted-foreground">{emptyMessage}</p>;
  }

  return (
    <div className="flex flex-col gap-4">
      <div className="flex h-3 w-full gap-0.5 overflow-hidden rounded-full" role="img" aria-label={segments.map((s) => `${s.label} ${s.valueLabel}`).join(", ")}>
        {segments
          .filter((segment) => segment.value > 0)
          .map((segment) => (
            <div key={segment.key} style={{ width: `${(segment.value / total) * 100}%`, background: segment.color }} />
          ))}
      </div>
      <ul className="grid gap-3 sm:grid-cols-2">
        {segments.map((segment) => (
          <li key={segment.key} className="flex items-start gap-2.5">
            <span aria-hidden className="mt-1 size-2.5 shrink-0 rounded-sm" style={{ background: segment.color }} />
            <div>
              <p className="text-sm text-muted-foreground">{segment.label}</p>
              <p className="text-lg font-semibold tabular-nums">{segment.valueLabel}</p>
              <p className="text-xs text-muted-foreground tabular-nums">{formatPercent(segment.value / total)} of the total</p>
            </div>
          </li>
        ))}
      </ul>
    </div>
  );
}
