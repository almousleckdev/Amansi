import { ArrowDownRight, ArrowUpRight, Minus } from "lucide-react";
import { cn } from "@/lib/utils";
import { formatDelta, type Delta } from "@/lib/analytics/format";

type DeltaBadgeProps = {
  delta: Delta | null;
  lowerIsBetter?: boolean;
  className?: string;
};

export function DeltaBadge({ delta, lowerIsBetter = false, className }: DeltaBadgeProps) {
  if (delta === null) return null;

  const improved = delta.kind === "up" ? !lowerIsBetter : delta.kind === "down" ? lowerIsBetter : null;
  const tone =
    delta.kind === "new" || delta.kind === "flat"
      ? "bg-muted text-muted-foreground"
      : improved
        ? "bg-success/10 text-success"
        : "bg-destructive/10 text-destructive";
  const Icon = delta.kind === "up" ? ArrowUpRight : delta.kind === "down" ? ArrowDownRight : Minus;

  return (
    <span className={cn("inline-flex items-center gap-0.5 rounded-full px-2 py-0.5 text-xs font-medium tabular-nums", tone, className)}>
      <Icon className="size-3" aria-hidden />
      {formatDelta(delta)}
    </span>
  );
}
