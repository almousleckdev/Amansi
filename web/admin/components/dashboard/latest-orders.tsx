"use client";

import Link from "next/link";
import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { ArrowRight, ShoppingCart } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ChartCard } from "@/components/analytics/chart-card";
import { ReportError } from "@/components/analytics/report-state";
import { OrderDetailSheet } from "@/components/orders/order-detail-sheet";
import { clientFetch } from "@/lib/api/client";
import { formatFranc } from "@/lib/analytics/format";
import { ORDER_STATUS_LABELS, orderStatusVariant } from "@/lib/orders/presentation";
import type { AdminOrderPage } from "@/lib/orders/admin-order-page";

const LATEST_COUNT = 6;
const REFRESH_MS = 30_000;

export function LatestOrders() {
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const query = useQuery({
    queryKey: ["orders", "dashboard-latest"],
    queryFn: () => clientFetch<AdminOrderPage>(`/api/orders?page=0&size=${LATEST_COUNT}`),
    refetchInterval: REFRESH_MS,
  });
  const orders = query.data?.items ?? [];

  return (
    <ChartCard
      title="Latest orders"
      description="The newest orders on the platform, paid or not."
      action={
        <Button asChild variant="ghost" size="sm">
          <Link href="/orders">
            All orders <ArrowRight className="size-4" aria-hidden />
          </Link>
        </Button>
      }
    >
      {query.isLoading ? <Skeleton className="h-40 w-full" /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}
      {query.isSuccess && orders.length === 0 ? (
        <EmptyState icon={ShoppingCart} title="No orders yet" description="Orders appear here as soon as customers place them." />
      ) : null}
      {orders.length > 0 ? (
        <div className="overflow-hidden rounded-xl border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Order</TableHead>
                <TableHead>Restaurant</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Total</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {orders.map(({ order }) => (
                <TableRow key={order.id} className="cursor-pointer" onClick={() => setSelectedId(order.id)}>
                  <TableCell className="font-medium">{order.reference}</TableCell>
                  <TableCell>{order.business.displayName}</TableCell>
                  <TableCell>
                    <Badge variant={orderStatusVariant(order.status)}>{ORDER_STATUS_LABELS[order.status]}</Badge>
                  </TableCell>
                  <TableCell className="text-right tabular-nums">{formatFranc(order.total.amountMinorUnits)}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}
      <OrderDetailSheet orderId={selectedId} onClose={() => setSelectedId(null)} />
    </ChartCard>
  );
}
