"use client";

import { useNow } from "@/hooks/use-now";
import { remainingMs } from "@/lib/orders/countdown";
import { respondFractionLeft } from "@/lib/orders/respond-window";
import { isUrgent } from "@/lib/orders/time";
import { cn } from "@/lib/utils";

type RespondBarProps = {
  startedAt: string;
  respondBy: string;
};

export function RespondBar({ startedAt, respondBy }: RespondBarProps) {
  const now = useNow(1000);
  const fraction = respondFractionLeft(startedAt, respondBy, now);
  const urgent = isUrgent(remainingMs(respondBy, now));

  return (
    <div className="h-1.5 w-full overflow-hidden rounded-full bg-muted" role="presentation">
      <div
        className={cn("h-full rounded-full transition-[width] duration-1000 ease-linear", urgent ? "bg-destructive" : "bg-primary")}
        style={{ width: `${fraction * 100}%` }}
      />
    </div>
  );
}
