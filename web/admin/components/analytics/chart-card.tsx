import { Card } from "@/components/ui/card";
import { cn } from "@/lib/utils";

type ChartCardProps = {
  title: string;
  description?: string;
  action?: React.ReactNode;
  className?: string;
  children: React.ReactNode;
};

export function ChartCard({ title, description, action, className, children }: ChartCardProps) {
  return (
    <Card className={cn("gap-4 p-5", className)}>
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="space-y-0.5">
          <h2 className="text-base font-semibold tracking-tight">{title}</h2>
          {description ? <p className="text-sm text-muted-foreground">{description}</p> : null}
        </div>
        {action}
      </div>
      {children}
    </Card>
  );
}

export type LegendItem = { label: string; color: string; dashed?: boolean };

function swatchStyle({ color, dashed }: LegendItem): React.CSSProperties {
  if (dashed) {
    return { width: 18, height: 2, background: `repeating-linear-gradient(90deg, ${color} 0 4px, transparent 4px 7px)` };
  }
  return { width: 8, height: 8, borderRadius: 2, background: color };
}

export function Legend({ items }: { items: LegendItem[] }) {
  return (
    <ul className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
      {items.map((item) => (
        <li key={item.label} className="flex items-center gap-1.5">
          <span aria-hidden className="inline-block" style={swatchStyle(item)} />
          {item.label}
        </li>
      ))}
    </ul>
  );
}
