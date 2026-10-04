"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { ChevronLeft, ChevronRight, Search, ShoppingCart } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { StatusFilterChips } from "@/components/detail/status-filter-chips";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import {
  ORDERS_PAGE_SIZE,
  ORDER_STATUS_FILTERS,
  ORDER_STATUS_LABELS,
  formatMoney,
  orderStatusVariant,
} from "@/lib/orders/presentation";
import type { AdminOrderPage, OrderStatus } from "@/lib/orders/types";
import { ApiError } from "@/types/api";
import { OrderDetailSheet } from "./order-detail-sheet";

export function OrderList() {
  const [status, setStatus] = useState<OrderStatus | "ALL">("ALL");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["orders", status, search, page],
    queryFn: () => {
      const params = new URLSearchParams({ page: String(page), size: String(ORDERS_PAGE_SIZE) });
      if (search.trim()) params.set("search", search.trim());
      if (status !== "ALL") params.set("status", status);
      return clientFetch<AdminOrderPage>(`/api/orders?${params.toString()}`);
    },
    placeholderData: keepPreviousData,
    refetchInterval: 15_000,
  });

  const totalPages = data ? Math.max(1, Math.ceil(data.total / data.size)) : 1;

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Orders</h1>
        <p className="text-sm text-muted-foreground">Every order placed on Amansi, across all restaurants.</p>
      </div>

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <StatusFilterChips
          options={ORDER_STATUS_FILTERS}
          selected={status}
          counts={{}}
          onSelect={(value) => {
            setStatus(value);
            setPage(0);
          }}
        />
        <div className="relative w-full sm:w-72">
          <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            value={search}
            onChange={(event) => {
              setSearch(event.target.value);
              setPage(0);
            }}
            placeholder="Search by reference or restaurant"
            className="pl-8"
          />
        </div>
      </div>

      {isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
          <Skeleton className="h-10 w-full" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && data.items.length === 0 ? (
        <EmptyState icon={ShoppingCart} title="No orders found" description="Nothing matches the current search and filter." />
      ) : null}

      {data && data.items.length > 0 ? (
        <div className="rounded-lg border">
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
        <div className="flex items-center justify-between text-sm text-muted-foreground">
          <span>
            Page {page + 1} of {totalPages} · {data.total} orders
          </span>
          <div className="flex gap-2">
            <Button variant="outline" size="sm" disabled={page === 0} onClick={() => setPage((current) => current - 1)}>
              <ChevronLeft className="size-4" />
              Previous
            </Button>
            <Button variant="outline" size="sm" disabled={page + 1 >= totalPages} onClick={() => setPage((current) => current + 1)}>
              Next
              <ChevronRight className="size-4" />
            </Button>
          </div>
        </div>
      ) : null}

      <OrderDetailSheet orderId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
