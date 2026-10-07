"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { LiveMap } from "@/components/deliveries/live-map";
import { DeliveryDetailSheet } from "@/components/deliveries/delivery-detail-sheet";
import { useDrivers } from "@/components/deliveries/use-driver-names";
import { useAuth } from "@/components/providers/auth-provider";
import { useNow } from "@/hooks/use-now";
import {
  DELIVERIES_REFETCH_INTERVAL_MS,
  DELIVERY_GROUP_STATUSES,
  DELIVERY_STATUS_LABELS,
  deliveryStatusVariant,
  formatAge,
  minutesSince,
} from "@/lib/deliveries/presentation";
import { DELIVERIES_KEY, fetchDeliveries } from "@/lib/deliveries/queries";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";
import type { DeliveryStatus } from "@/lib/deliveries/delivery-status";
import { ApiError } from "@/types/api-error";

const LIVE_STATUSES: DeliveryStatus[] = [...DELIVERY_GROUP_STATUSES.ATTENTION, ...DELIVERY_GROUP_STATUSES.IN_PROGRESS];
const LIVE_PAGE_SIZE = 100;

const COLUMNS: { title: string; statuses: DeliveryStatus[]; empty: string }[] = [
  { title: "Needs a rider", statuses: ["UNASSIGNED", "DISPATCH_FAILED"], empty: "Every delivery has a rider." },
  { title: "Going to the restaurant", statuses: ["ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR"], empty: "Nobody on the way to a restaurant." },
  { title: "Delivering", statuses: ["PICKED_UP", "EN_ROUTE_TO_CUSTOMER", "ARRIVED_AT_CUSTOMER"], empty: "Nothing on the road." },
];

export function LiveDeliveriesPage() {
  const { can } = useAuth();
  const { nameOf } = useDrivers();
  const now = useNow(30_000);
  const [search, setSearch] = useState("");
  const [selected, setSelected] = useState<AdminDelivery | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...DELIVERIES_KEY, "live"],
    queryFn: () => fetchDeliveries(LIVE_STATUSES, 0, LIVE_PAGE_SIZE),
    refetchInterval: DELIVERIES_REFETCH_INTERVAL_MS / 3,
  });
  const term = search.trim().toLowerCase();
  const deliveries = (data?.items ?? []).filter(
    (delivery) =>
      term === "" ||
      delivery.orderReference.toLowerCase().includes(term) ||
      delivery.pickup.name.toLowerCase().includes(term) ||
      (nameOf(delivery.driverId) ?? "").toLowerCase().includes(term),
  );

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Live deliveries" description="What is on the road right now. This board refreshes by itself every few seconds." />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Order, restaurant or rider" label="Search live deliveries" />}
        activeCount={term === "" ? 0 : 1}
        onClear={() => setSearch("")}
        summary={data ? `${deliveries.length} on the board` : undefined}
      />

      {isLoading ? <Skeleton className="h-40 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data ? <LiveMap deliveries={deliveries} onSelect={setSelected} /> : null}

      {data ? (
        <div className="grid gap-4 lg:grid-cols-3">
          {COLUMNS.map((column) => {
            const items = deliveries.filter((delivery) => column.statuses.includes(delivery.status));
            return (
              <section key={column.title} aria-label={column.title} className="flex flex-col gap-3 rounded-2xl border bg-muted/30 p-3">
                <h2 className="flex items-center justify-between text-sm font-semibold">
                  {column.title}
                  <Badge variant="secondary">{items.length}</Badge>
                </h2>
                {items.length === 0 ? <p className="py-6 text-center text-sm text-muted-foreground">{column.empty}</p> : null}
                <ul className="flex flex-col gap-2">
                  {items.map((delivery) => (
                    <li key={delivery.id}>
                      <button
                        type="button"
                        onClick={() => setSelected(delivery)}
                        className="flex w-full flex-col gap-1 rounded-xl border bg-card p-3 text-left hover:bg-muted/60"
                      >
                        <span className="flex items-center justify-between gap-2">
                          <span className="font-medium">{delivery.orderReference}</span>
                          <span className="text-xs text-muted-foreground">{formatAge(minutesSince(delivery.createdAt, now))}</span>
                        </span>
                        <span className="text-sm text-muted-foreground">
                          {delivery.pickup.name} → {delivery.dropoff.landmark}
                        </span>
                        <span className="flex items-center justify-between gap-2">
                          <Badge variant={deliveryStatusVariant(delivery.status)}>{DELIVERY_STATUS_LABELS[delivery.status]}</Badge>
                          <span className="text-xs">{nameOf(delivery.driverId) ?? "No rider"}</span>
                        </span>
                      </button>
                    </li>
                  ))}
                </ul>
              </section>
            );
          })}
        </div>
      ) : null}

      <DeliveryDetailSheet
        delivery={selected}
        riderName={nameOf(selected?.driverId ?? null)}
        canManage={can("DELIVERY_MANAGE")}
        onClose={() => setSelected(null)}
      />
    </div>
  );
}
