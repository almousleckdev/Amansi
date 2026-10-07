"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ReportError } from "@/components/analytics/report-state";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { formatFranc } from "@/lib/analytics/format";
import { fetchPayoutOrders } from "@/lib/analytics/queries";
import { cn } from "@/lib/utils";

const PAGE_SIZE = 10;
const DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function PayoutOrdersList({ businessId }: { businessId: string }) {
  const [page, setPage] = useState(0);
  const query = useQuery({
    queryKey: ["reports", "payout-orders", businessId, page],
    queryFn: () => fetchPayoutOrders(businessId, page, PAGE_SIZE),
    placeholderData: keepPreviousData,
  });

  if (query.isLoading) return <Skeleton className="h-40 w-full rounded-xl" />;
  if (query.isError) return <ReportError error={query.error} onRetry={() => void query.refetch()} />;
  const orders = query.data;
  if (!orders) return null;

  return (
    <div className="flex flex-col gap-3">
      <div className="overflow-hidden rounded-xl border bg-card">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Order</TableHead>
              <TableHead>Paid</TableHead>
              <TableHead className="text-right">Food sales</TableHead>
              <TableHead className="text-right">Counted</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {orders.items.map((order) => (
              <TableRow key={order.id}>
                <TableCell>
                  <span className="block font-mono text-sm">{order.reference}</span>
                  <span className="block text-xs text-muted-foreground">{order.locationName}</span>
                </TableCell>
                <TableCell className="text-muted-foreground">{DATE.format(new Date(order.paidAt))}</TableCell>
                <TableCell className={cn("text-right tabular-nums", order.refunded && "text-muted-foreground line-through")}>
                  {formatFranc(order.foodSales)}
                </TableCell>
                <TableCell className="text-right">
                  <Badge variant={order.refunded ? "secondary" : "default"}>{order.refunded ? "Refunded" : "Owed"}</Badge>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
      {orders.total > PAGE_SIZE ? <PaginationBar page={page} size={PAGE_SIZE} total={orders.total} onPageChange={setPage} /> : null}
    </div>
  );
}
