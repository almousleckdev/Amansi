import { cn } from "@/lib/utils";

export type BarListItem = {
  key: string;
  label: string;
  value: number;
  valueLabel: string;
  detail?: string;
};

type BarListProps = {
  items: BarListItem[];
  emptyMessage: string;
  className?: string;
};

export function BarList({ items, emptyMessage, className }: BarListProps) {
  if (items.length === 0) {
    return <p className="py-6 text-center text-sm text-muted-foreground">{emptyMessage}</p>;
  }
  const largest = Math.max(...items.map((item) => item.value), 1);

  return (
    <ol className={cn("flex flex-col gap-3", className)}>
      {items.map((item) => (
        <li key={item.key} className="flex flex-col gap-1.5">
          <div className="flex items-baseline justify-between gap-3 text-sm">
            <span className="min-w-0 truncate font-medium">{item.label}</span>
            <span className="shrink-0 tabular-nums">{item.valueLabel}</span>
          </div>
          <div className="h-2 overflow-hidden rounded-full bg-muted" role="presentation">
            <div
              className="h-full rounded-full bg-viz-1"
              style={{ width: `${Math.max((item.value / largest) * 100, item.value > 0 ? 2 : 0)}%` }}
            />
          </div>
          {item.detail ? <p className="text-xs text-muted-foreground">{item.detail}</p> : null}
        </li>
      ))}
    </ol>
  );
}
