"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { RefreshCw } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { ViewSelect } from "@/components/filters/view-select";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { ErrorState } from "@/components/feedback/error-state";
import { OrderDetailSheet } from "@/components/orders/order-detail-sheet";
import { OrderTicketBoard } from "@/components/orders/order-ticket-board";
import { PageHeader } from "@/components/layout/page-header";
import { OrderList } from "@/components/orders/order-list";
import { ORDERS_KEY, ORDERS_REFETCH_INTERVAL_MS, ORDER_COUNTS_KEY, fetchOrderCounts, fetchOrders } from "@/lib/orders/queries";
import { ORDER_STATUS_LABELS } from "@/lib/orders/status";
import type { OrderCounts } from "@/lib/orders/order-counts";
import type { OrderSort } from "@/lib/orders/order-sort";
import type { OrderStatus } from "@/lib/orders/order-status";
import { ApiError } from "@/types/api-error";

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
  const [statusFilter, setStatusFilter] = useState<OrderStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [page, setPage] = useState(0);
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null);

  const activeStatuses = tabs ? tabs[activeTab].statuses : showStatusFilter && statusFilter !== ALL_OPTIONS ? [statusFilter] : statuses;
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

  function handleStatusFilterChange(value: OrderStatus | typeof ALL_OPTIONS) {
    setStatusFilter(value);
    setPage(0);
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title={title}
        description={description}
        actions={
          <Button variant="outline" size="sm" onClick={handleRefresh}>
            <RefreshCw className="size-4" />
            Refresh
          </Button>
        }
      />

      {tabs ? (
        <FilterBar activeCount={0} onClear={() => undefined}>
          <ViewSelect
            label="Stage"
            value={String(activeTab)}
            options={tabs.map((tab, index) => ({
              value: String(index),
              label: tab.label,
              count: tabCount(countsQuery.data, tab.statuses),
            }))}
            onChange={(value) => handleTabChange(Number(value))}
          />
        </FilterBar>
      ) : null}

      {showStatusFilter ? (
        <FilterBar activeCount={statusFilter !== ALL_OPTIONS ? 1 : 0} onClear={() => handleStatusFilterChange(ALL_OPTIONS)}>
          <FilterSelect
            label="Status"
            allLabel="All statuses"
            value={statusFilter}
            options={statuses.map((status) => ({ value: status, label: ORDER_STATUS_LABELS[status] }))}
            onChange={handleStatusFilterChange}
          />
        </FilterBar>
      ) : null}

      {ordersQuery.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
        </div>
      ) : null}

      {ordersQuery.isError ? <ErrorState message={errorMessage} onRetry={() => void ordersQuery.refetch()} /> : null}

      {ordersQuery.isSuccess && orders.length === 0 && !pageIsPastTheEnd ? <EmptyState title={emptyTitle} description={emptyDescription} /> : null}

      {ordersQuery.isSuccess && orders.length > 0 ? (
        <>
          {tabs ? (
            <OrderTicketBoard orders={orders} onSelect={(order) => setSelectedOrderId(order.id)} />
          ) : (
            <OrderList orders={orders} onSelect={(order) => setSelectedOrderId(order.id)} />
          )}
          <PaginationBar page={page} size={PAGE_SIZE} total={total} onPageChange={setPage} />
        </>
      ) : null}

      <OrderDetailSheet orderId={selectedOrderId} onClose={() => setSelectedOrderId(null)} />
    </div>
  );
}
