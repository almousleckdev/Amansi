"use client";

import { useState } from "react";
import { useSearchParams } from "next/navigation";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Truck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { PageHeader } from "@/components/layout/page-header";
import { DeliveryDetailSheet } from "@/components/deliveries/delivery-detail-sheet";
import { useDrivers } from "@/components/deliveries/use-driver-names";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import {
  DELIVERIES_PAGE_SIZE,
  DELIVERIES_REFETCH_INTERVAL_MS,
  DELIVERY_GROUP_OPTIONS,
  DELIVERY_STATUS_LABELS,
  deliveryStatusVariant,
} from "@/lib/deliveries/presentation";
import { DELIVERIES_KEY, fetchDelivery, fetchDeliveries, statusesOf } from "@/lib/deliveries/queries";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";
import type { DeliveryGroup } from "@/lib/deliveries/delivery-group";
import { formatMoney } from "@/lib/orders/presentation";
import { ApiError } from "@/types/api-error";

export function DeliveryListPage() {
  const { can } = useAuth();
  const { nameOf } = useDrivers();
  const [group, setGroup] = useState<DeliveryGroup | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [page, setPage] = useState(0);
  const [picked, setPicked] = useState<AdminDelivery | null>(null);
  const [dismissedLink, setDismissedLink] = useState<string | null>(null);
  const linkedId = useSearchParams().get("delivery");
  const linked = useQuery({
    queryKey: [...DELIVERIES_KEY, "one", linkedId],
    queryFn: () => fetchDelivery(linkedId as string),
    enabled: linkedId !== null && linkedId !== dismissedLink,
    refetchInterval: DELIVERIES_REFETCH_INTERVAL_MS,
  });
  const selected = picked ?? (linkedId !== dismissedLink ? (linked.data ?? null) : null);
  const closeSheet = () => {
    setPicked(null);
    setDismissedLink(linkedId);
  };

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...DELIVERIES_KEY, "list", group, page],
    queryFn: () => fetchDeliveries(statusesOf(group), page),
    placeholderData: keepPreviousData,
    refetchInterval: DELIVERIES_REFETCH_INTERVAL_MS,
  });
  const deliveries = data?.items ?? [];

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Deliveries" description="Every delivery, from the first offer to the customer's door." />

      <FilterBar
        activeCount={group !== ALL_OPTIONS ? 1 : 0}
        onClear={() => {
          setGroup(ALL_OPTIONS);
          setPage(0);
        }}
        summary={data ? `${data.total} deliveries` : undefined}
      >
        <FilterSelect
          label="Show"
          allLabel="All deliveries"
          value={group}
          options={DELIVERY_GROUP_OPTIONS}
          onChange={(value) => {
            setGroup(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? <Skeleton className="h-40 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && deliveries.length === 0 ? (
        <EmptyState icon={Truck} title="No delivery found" description="Deliveries appear here as soon as a restaurant marks an order ready." />
      ) : null}

      {deliveries.length > 0 ? (
        <div className="rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Order</TableHead>
                <TableHead>Status</TableHead>
                <TableHead>Restaurant</TableHead>
                <TableHead>Rider</TableHead>
                <TableHead className="text-right">Fee</TableHead>
                <TableHead>Created</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {deliveries.map((delivery) => (
                <TableRow key={delivery.id} onClick={() => setPicked(delivery)} className="cursor-pointer">
                  <TableCell className="font-medium">{delivery.orderReference}</TableCell>
                  <TableCell>
                    <Badge variant={deliveryStatusVariant(delivery.status)}>{DELIVERY_STATUS_LABELS[delivery.status]}</Badge>
                  </TableCell>
                  <TableCell>{delivery.pickup.name}</TableCell>
                  <TableCell>{nameOf(delivery.driverId) ?? "—"}</TableCell>
                  <TableCell className="text-right tabular-nums">{formatMoney(delivery.deliveryFee)}</TableCell>
                  <TableCell>{new Date(delivery.createdAt).toLocaleString()}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {data && data.total > DELIVERIES_PAGE_SIZE ? (
        <PaginationBar page={page} size={DELIVERIES_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      <DeliveryDetailSheet
        delivery={selected}
        riderName={nameOf(selected?.driverId ?? null)}
        canManage={can("DELIVERY_MANAGE")}
        onClose={closeSheet}
      />
    </div>
  );
}
