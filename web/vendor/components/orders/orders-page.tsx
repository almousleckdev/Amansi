"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { RefreshCw } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { CountTabs } from "@/components/navigation/count-tabs";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { ErrorState } from "@/components/feedback/error-state";
import { OrderDetailSheet } from "@/components/orders/order-detail-sheet";
import { OrderList } from "@/components/orders/order-list";
import { ORDERS_KEY, ORDERS_REFETCH_INTERVAL_MS, ORDER_COUNTS_KEY, fetchOrderCounts, fetchOrders } from "@/lib/orders/queries";
import { ORDER_STATUS_LABELS } from "@/lib/orders/status";
import type { OrderCounts, OrderSort, OrderStatus } from "@/lib/orders/types";
import { ApiError } from "@/types/api";

const PAGE_SIZE = 20;

type OrdersPageTab = { label: string; statuses: OrderStatus[]; sort: OrderSort };

type OrdersPageProps = {
  title: string;
  description: string;
  statuses: OrderStatus[];
  tabs?: OrdersPageTab[];
  defaultSort: OrderSort;
  showStatusFilter?: boolean;
  emptyTitle: string;
  emptyDescription: string;
};

function tabCount(counts: OrderCounts | undefined, statuses: OrderStatus[]): number {
  if (!counts) return 0;
  return statuses.reduce((sum, status) => sum + counts[status], 0);
}

export function OrdersPage({ title, description, statuses, tabs, defaultSort, showStatusFilter, emptyTitle, emptyDescription }: OrdersPageProps) {
  const [activeTab, setActiveTab] = useState(0);
  const [statusFilter, setStatusFilter] = useState<OrderStatus | "ALL">("ALL");
  const [page, setPage] = useState(0);
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null);

  const activeStatuses = tabs ? tabs[activeTab].statuses : showStatusFilter && statusFilter !== "ALL" ? [statusFilter] : statuses;
  const activeSort = tabs ? tabs[activeTab].sort : defaultSort;

  const ordersQuery = useQuery({
    queryKey: [...ORDERS_KEY, activeStatuses, activeSort, page],
    queryFn: () => fetchOrders({ statuses: activeStatuses, sort: activeSort, page, size: PAGE_SIZE }),
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });

  const countsQuery = useQuery({
    queryKey: ORDER_COUNTS_KEY,
    queryFn: fetchOrderCounts,
    enabled: Boolean(tabs && tabs.length > 0),
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });

  const orders = ordersQuery.data?.items ?? [];
  const total = ordersQuery.data?.total ?? 0;
  const pageIsPastTheEnd = ordersQuery.isSuccess && page > 0 && total > 0 && orders.length === 0;

  if (pageIsPastTheEnd) {
    setPage(Math.min(page - 1, Math.ceil(total / PAGE_SIZE) - 1));
  }

  const errorMessage = useMemo(
    () => (ordersQuery.error instanceof ApiError ? ordersQuery.error.message : undefined),
    [ordersQuery.error],
  );

  function handleRefresh() {
    void ordersQuery.refetch();
    if (tabs && tabs.length > 0) {
      void countsQuery.refetch();
    }
  }

  function handleTabChange(index: number) {
    setActiveTab(index);
    setPage(0);
  }

  function handleStatusFilterChange(value: string) {
    setStatusFilter(value as OrderStatus | "ALL");
    setPage(0);
  }

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="space-y-1">
          <h1 className="text-2xl font-semibold tracking-tight">{title}</h1>
          <p className="text-sm text-muted-foreground">{description}</p>
        </div>
        <Button variant="outline" size="sm" onClick={handleRefresh}>
          <RefreshCw className="size-4" />
          Refresh
        </Button>
      </div>

      {tabs ? (
        <CountTabs
          tabs={tabs.map((tab) => ({ label: tab.label, count: tabCount(countsQuery.data, tab.statuses) }))}
          activeIndex={activeTab}
          onChange={handleTabChange}
        />
      ) : null}

      {showStatusFilter ? (
        <Select value={statusFilter} onValueChange={handleStatusFilterChange}>
          <SelectTrigger className="w-56">
            <SelectValue placeholder="All statuses" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="ALL">All statuses</SelectItem>
            {statuses.map((status) => (
              <SelectItem key={status} value={status}>
                {ORDER_STATUS_LABELS[status]}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      ) : null}

      {ordersQuery.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full" />
          <Skeleton className="h-14 w-full" />
          <Skeleton className="h-14 w-full" />
        </div>
      ) : null}

      {ordersQuery.isError ? <ErrorState message={errorMessage} onRetry={() => void ordersQuery.refetch()} /> : null}

      {ordersQuery.isSuccess && orders.length === 0 && !pageIsPastTheEnd ? <EmptyState title={emptyTitle} description={emptyDescription} /> : null}

      {ordersQuery.isSuccess && orders.length > 0 ? (
        <>
          <OrderList orders={orders} onSelect={(order) => setSelectedOrderId(order.id)} />
          <PaginationBar page={page} size={PAGE_SIZE} total={total} onPageChange={setPage} />
        </>
      ) : null}

      <OrderDetailSheet orderId={selectedOrderId} onClose={() => setSelectedOrderId(null)} />
    </div>
  );
}
