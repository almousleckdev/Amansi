"use client";

import { useNow } from "@/hooks/use-now";
import { formatCountdown, remainingMs } from "@/lib/orders/countdown";

export function RespondCountdown({ respondBy }: { respondBy: string }) {
  const remaining = remainingMs(respondBy, useNow(1000));

  if (remaining === 0) {
    return <span className="text-xs text-muted-foreground">Waiting for refresh</span>;
  }
  return <span className="text-xs text-muted-foreground">Respond within {formatCountdown(remaining)}</span>;
}
