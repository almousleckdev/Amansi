"use client";

import { useNow } from "@/hooks/use-now";
import { formatCountdown, remainingMs } from "@/lib/orders/countdown";
import { isUrgent } from "@/lib/orders/time";
import { cn } from "@/lib/utils";

export function RespondCountdown({ respondBy }: { respondBy: string }) {
  const remaining = remainingMs(respondBy, useNow(1000));

  if (remaining === 0) {
    return <span className="text-xs text-muted-foreground">Waiting for refresh</span>;
  }
  return (
    <span className={cn("text-xs tabular-nums", isUrgent(remaining) ? "font-medium text-destructive" : "text-muted-foreground")}>
      Respond within {formatCountdown(remaining)}
    </span>
  );
}
