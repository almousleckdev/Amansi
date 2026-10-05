"use client";

import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { ArrowRight, ShoppingCart } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ChartCard } from "@/components/analytics/chart-card";
import { OrderList } from "@/components/orders/order-list";
import { ALL_STATUSES } from "@/lib/orders/status";
import { ORDERS_KEY, ORDERS_REFETCH_INTERVAL_MS, fetchOrders } from "@/lib/orders/queries";

const RECENT_COUNT = 6;

export function RecentOrders({ onSelect }: { onSelect: (orderId: string) => void }) {
  const query = useQuery({
    queryKey: [...ORDERS_KEY, "dashboard-recent"],
    queryFn: () => fetchOrders({ statuses: ALL_STATUSES, sort: "newest", page: 0, size: RECENT_COUNT }),
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
  });
  const orders = query.data?.items ?? [];

  return (
    <ChartCard
      title="Latest orders"
      description="The most recent paid orders, whatever their status."
      action={
        <Button asChild variant="ghost" size="sm">
          <Link href="/orders/all">
            All orders <ArrowRight className="size-4" aria-hidden />
          </Link>
        </Button>
      }
    >
      {query.isLoading ? <Skeleton className="h-40 w-full" /> : null}
      {query.isSuccess && orders.length === 0 ? (
        <EmptyState icon={ShoppingCart} title="No orders yet" description="Your first paid order will appear here." />
      ) : null}
      {orders.length > 0 ? <OrderList orders={orders} onSelect={(order) => onSelect(order.id)} /> : null}
    </ChartCard>
  );
}
