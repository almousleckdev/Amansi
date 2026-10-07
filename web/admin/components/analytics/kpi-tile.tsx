import { Card } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { DeltaBadge } from "@/components/analytics/delta-badge";
import { Sparkline } from "@/components/analytics/sparkline";
import type { Delta } from "@/lib/analytics/format";

type KpiTileProps = {
  label: string;
  value: string;
  delta?: Delta | null;
  lowerIsBetter?: boolean;
  caption?: string;
  trend?: number[];
};

export function KpiTile({ label, value, delta = null, lowerIsBetter, caption, trend }: KpiTileProps) {
  return (
    <Card className="gap-3 p-4">
      <div className="flex items-start justify-between gap-2">
        <p className="text-sm text-muted-foreground">{label}</p>
        <DeltaBadge delta={delta} lowerIsBetter={lowerIsBetter} />
      </div>
      <p className="text-[1.65rem] leading-none font-semibold tracking-tight tabular-nums">{value}</p>
      {trend && trend.length > 1 ? <Sparkline values={trend} label={`${label} trend`} /> : null}
      {caption ? <p className="text-xs text-muted-foreground">{caption}</p> : null}
    </Card>
  );
}

export function KpiTileSkeleton() {
  return (
    <Card className="gap-3 p-4">
      <Skeleton className="h-4 w-24" />
      <Skeleton className="h-8 w-32" />
      <Skeleton className="h-9 w-full" />
    </Card>
  );
}
