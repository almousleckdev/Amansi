import { formatFranc } from "@/lib/analytics/format";
import { cn } from "@/lib/utils";

type PayoutFigureProps = {
  label: string;
  amount: number;
  emphasis?: boolean;
};

export function PayoutFigure({ label, amount, emphasis = false }: PayoutFigureProps) {
  return (
    <div className={cn("rounded-xl border bg-card p-3", emphasis && "border-primary/40 bg-primary/5")}>
      <dt className="text-xs text-muted-foreground">{label}</dt>
      <dd className={cn("mt-1 font-display text-lg font-semibold tabular-nums", emphasis && "text-primary")}>
        {formatFranc(amount)}
      </dd>
    </div>
  );
}
