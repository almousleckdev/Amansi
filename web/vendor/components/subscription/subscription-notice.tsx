"use client";

import { useQuery } from "@tanstack/react-query";
import { CalendarClock, TriangleAlert } from "lucide-react";
import { useNow } from "@/hooks/use-now";
import { SUBSCRIPTION_KEY, SUBSCRIPTION_REFETCH_INTERVAL_MS, fetchSubscription } from "@/lib/subscription/queries";
import { subscriptionNotice } from "@/lib/subscription/presentation";
import { cn } from "@/lib/utils";

const MINUTE_MS = 60_000;

export function SubscriptionNotice({ className }: { className?: string }) {
  const now = useNow(MINUTE_MS);
  const query = useQuery({
    queryKey: SUBSCRIPTION_KEY,
    queryFn: fetchSubscription,
    refetchInterval: SUBSCRIPTION_REFETCH_INTERVAL_MS,
    retry: false,
  });
  const notice = query.data ? subscriptionNotice(query.data.subscription, now) : null;

  if (!notice) return null;
  const urgent = notice.tone !== "reminder";
  const Icon = urgent ? TriangleAlert : CalendarClock;

  return (
    <div
      role="status"
      className={cn(
        "flex items-start gap-3 rounded-2xl border p-4 text-sm",
        notice.tone === "reminder" && "border-attention/40 bg-attention-soft/50",
        notice.tone === "warning" && "border-attention bg-attention-soft",
        notice.tone === "suspended" && "border-destructive/40 bg-destructive/5",
        className,
      )}
    >
      <Icon className={cn("mt-0.5 size-4 shrink-0", notice.tone === "suspended" && "text-destructive")} aria-hidden />
      <div>
        <p className="font-medium">{notice.title}</p>
        <p className="mt-0.5 text-muted-foreground">{notice.message}</p>
      </div>
    </div>
  );
}
