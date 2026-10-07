"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { RefreshCw, Truck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { DeliveryHistoryTable } from "@/components/deliveries/delivery-history-table";
import { DELIVERIES_KEY, DELIVERIES_REFETCH_INTERVAL_MS, fetchDeliveries } from "@/lib/deliveries/queries";
import { ApiError } from "@/types/api-error";

const PAGE_SIZE = 20;

export function DeliveryHistoryPage() {
  const [page, setPage] = useState(0);
  const deliveries = useQuery({
    queryKey: [...DELIVERIES_KEY, page],
    queryFn: () => fetchDeliveries(page, PAGE_SIZE),
    refetchInterval: DELIVERIES_REFETCH_INTERVAL_MS,
  });
  const items = deliveries.data?.items ?? [];

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Delivery History"
        description="Every delivery of your orders, newest first, with the rider who took it."
        actions={
          <Button variant="outline" size="sm" onClick={() => void deliveries.refetch()}>
            <RefreshCw className="size-4" />
            Refresh
          </Button>
        }
      />

      {deliveries.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
        </div>
      ) : null}

      {deliveries.isError ? (
        <ErrorState
          message={deliveries.error instanceof ApiError ? deliveries.error.message : undefined}
          onRetry={() => void deliveries.refetch()}
        />
      ) : null}

      {deliveries.isSuccess && items.length === 0 ? (
        <EmptyState icon={Truck} title="No deliveries yet" description="Deliveries appear here once an order is ready for pickup." />
      ) : null}

      {deliveries.isSuccess && items.length > 0 ? (
        <>
          <DeliveryHistoryTable deliveries={items} />
          <PaginationBar page={page} size={PAGE_SIZE} total={deliveries.data.total} onPageChange={setPage} />
        </>
      ) : null}
    </div>
  );
}
