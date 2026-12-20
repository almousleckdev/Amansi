"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { ShoppingCart } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { DateRangeFilter } from "@/components/filters/date-range-filter";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { EMPTY_DATE_RANGE, isDateRangeActive, isDateRangeValid } from "@/lib/filters/date-range";
import {
  ORDERS_PAGE_SIZE,
  ORDER_STATUS_FILTERS,
  ORDER_STATUS_LABELS,
  formatMoney,
  orderStatusVariant,
} from "@/lib/orders/presentation";
import type { AdminOrderPage } from "@/lib/orders/admin-order-page";
import type { OrderStatus } from "@/lib/orders/order-status";
import { ApiError } from "@/types/api-error";
import { OrderDetailSheet } from "./order-detail-sheet";

export function OrderList() {
  const [status, setStatus] = useState<OrderStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [placed, setPlaced] = useState(EMPTY_DATE_RANGE);
  const [page, setPage] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["orders", status, debouncedSearch, placed, page],
    queryFn: () => {
      const params = new URLSearchParams({ page: String(page), size: String(ORDERS_PAGE_SIZE) });
      if (debouncedSearch.trim()) params.set("search", debouncedSearch.trim());
      if (placed.from) params.set("from", placed.from);
      if (placed.to) params.set("to", placed.to);
      if (status !== "ALL") params.set("status", status);
      return clientFetch<AdminOrderPage>(`/api/orders?${params.toString()}`);
    },
    placeholderData: keepPreviousData,
    enabled: isDateRangeValid(placed),
    refetchInterval: 15_000,
  });

  const activeCount = (status !== ALL_OPTIONS ? 1 : 0) + (isDateRangeActive(placed) ? 1 : 0) + (search.trim() !== "" ? 1 : 0);

  function clearFilters() {
    setStatus(ALL_OPTIONS);
    setPlaced(EMPTY_DATE_RANGE);
    setSearch("");
    setPage(0);
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Orders" description="Every order placed on Naddina, across all restaurants." />

      <FilterBar
        search={
          <SearchField
            value={search}
            onChange={(value) => {
              setSearch(value);
              setPage(0);
            }}
            placeholder="Reference or restaurant"
            label="Search orders"
          />
        }
        activeCount={activeCount}
        onClear={clearFilters}
        summary={data ? `${data.total} orders` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="All statuses"
          value={status}
          options={ORDER_STATUS_FILTERS.filter((option) => option.value !== "ALL").map((option) => ({
            value: option.value as OrderStatus,
            label: option.label,
          }))}
          onChange={(value) => {
            setStatus(value);
            setPage(0);
          }}
        />
        <DateRangeFilter
          label="Placed"
          value={placed}
          onChange={(value) => {
            setPlaced(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
          <Skeleton className="h-10 w-full rounded-xl" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && data.items.length === 0 ? (
        <EmptyState icon={ShoppingCart} title="No orders found" description="Nothing matches the current search and filter." />
      ) : null}

      {data && data.items.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Reference</TableHead>
                <TableHead>Restaurant</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Total</TableHead>
                <TableHead className="text-right">Placed</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.items.map(({ order }) => (
                <TableRow key={order.id} className="cursor-pointer" onClick={() => setSelectedId(order.id)}>
                  <TableCell className="font-medium">{order.reference}</TableCell>
                  <TableCell>
                    {order.business.displayName}
                    <span className="block text-xs text-muted-foreground">{order.location.name}</span>
                  </TableCell>
                  <TableCell>
                    <Badge variant={orderStatusVariant(order.status)}>{ORDER_STATUS_LABELS[order.status]}</Badge>
                  </TableCell>
                  <TableCell className="text-right">{formatMoney(order.total)}</TableCell>
                  <TableCell className="text-right text-muted-foreground">
                    {new Date(order.placedAt).toLocaleString()}
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {data && data.total > data.size ? (
        <PaginationBar page={page} size={data.size} total={data.total} onPageChange={setPage} />
      ) : null}

      <OrderDetailSheet orderId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
