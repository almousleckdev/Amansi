"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { ORDER_COUNTS_KEY, ORDERS_REFETCH_INTERVAL_MS, fetchOrderCounts } from "@/lib/orders/queries";
import type { OrderCounts } from "@/lib/orders/types";
import { ApiError } from "@/types/api";

function newOrdersMessage(count: number): string {
  if (count === 0) return "No new orders are waiting for your answer.";
  return count === 1 ? "1 new order is waiting for your answer." : `${count} new orders are waiting for your answer.`;
}

function Tile({ label, count, highlighted = false }: { label: string; count: number; highlighted?: boolean }) {
  return (
    <Link
      href="/orders/active"
      className={`flex flex-col gap-1 rounded-lg border p-4 transition-colors hover:bg-muted ${highlighted ? "border-primary bg-primary/5" : ""}`}
    >
      <span className="text-sm text-muted-foreground">{label}</span>
      <span className="text-3xl font-semibold tracking-tight">{count}</span>
    </Link>
  );
}

export function LiveOrderSummary() {
  const { can } = useAuth();
  const allowed = can("ORDER_READ");
  const { data, isLoading, isError, error, refetch } = useQuery<OrderCounts>({
    queryKey: ORDER_COUNTS_KEY,
    queryFn: fetchOrderCounts,
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
    enabled: allowed,
  });

  if (!allowed) return null;

  return (
    <Card>
      <CardHeader>
        <CardTitle>Orders</CardTitle>
        <CardDescription>{data ? newOrdersMessage(data.PLACED) : "Your live orders."}</CardDescription>
      </CardHeader>
      <CardContent>
        {isLoading ? (
          <div className="grid gap-3 sm:grid-cols-3">
            <Skeleton className="h-20 w-full" />
            <Skeleton className="h-20 w-full" />
            <Skeleton className="h-20 w-full" />
          </div>
        ) : null}

        {isError ? (
          <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
        ) : null}

        {data ? (
          <div className="grid gap-3 sm:grid-cols-3">
            <Tile label="New" count={data.PLACED} highlighted={data.PLACED > 0} />
            <Tile label="Being prepared" count={data.ACCEPTED + data.PREPARING} />
            <Tile label="Ready for pickup" count={data.READY_FOR_PICKUP} />
          </div>
        ) : null}
      </CardContent>
    </Card>
  );
}
