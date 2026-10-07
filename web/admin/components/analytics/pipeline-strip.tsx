import Link from "next/link";
import { formatNumber } from "@/lib/analytics/format";
import type { OverviewReport } from "@/lib/analytics/overview-report";
import { cn } from "@/lib/utils";

type Stage = { key: keyof OverviewReport["pipeline"]; label: string; hint: string };

const STAGES: Stage[] = [
  { key: "PENDING_PAYMENT", label: "Awaiting payment", hint: "Placed, not paid yet" },
  { key: "PLACED", label: "Waiting for the restaurant", hint: "Paid, not answered" },
  { key: "ACCEPTED", label: "Accepted", hint: "Restaurant said yes" },
  { key: "PREPARING", label: "Preparing", hint: "In the kitchen" },
  { key: "READY_FOR_PICKUP", label: "Ready for pickup", hint: "Waiting for a driver" },
];

export function PipelineStrip({ pipeline }: { pipeline: OverviewReport["pipeline"] }) {
  const largest = Math.max(...STAGES.map((stage) => pipeline[stage.key]), 1);
  return (
    <ol className="grid gap-3 sm:grid-cols-5">
      {STAGES.map((stage) => {
        const count = pipeline[stage.key];
        return (
          <li key={stage.key}>
            <Link
              href="/orders"
              className={cn(
                "flex h-full flex-col gap-2 rounded-xl border p-3 transition-colors hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-none",
                stage.key === "PLACED" && count > 0 && "border-primary bg-primary/5",
              )}
            >
              <span className="text-2xl leading-none font-semibold tabular-nums">{formatNumber(count)}</span>
              <span className="text-sm font-medium">{stage.label}</span>
              <span className="text-xs text-muted-foreground">{stage.hint}</span>
              <span className="mt-auto h-1.5 overflow-hidden rounded-full bg-muted" role="presentation">
                <span className="block h-full rounded-full bg-viz-1" style={{ width: `${(count / largest) * 100}%` }} />
              </span>
            </Link>
          </li>
        );
      })}
    </ol>
  );
}
