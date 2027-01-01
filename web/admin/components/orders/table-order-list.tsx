"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Utensils } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { clientFetch } from "@/lib/api/client";
import type { AdminTableOrder } from "@/lib/orders/admin-table-order";
import type { AdminTableOrderPage } from "@/lib/orders/admin-table-order-page";
import { formatOrderTime } from "@/lib/orders/format-order-time";
import { ORDERS_PAGE_SIZE, formatMoney } from "@/lib/orders/presentation";
import type { TablePayment } from "@/lib/orders/table-payment";
import {
  TABLE_PAYMENT_OPTIONS,
  tableOrderStatusLabel,
  tableOrderStatusVariant,
  tablePaymentLabel,
} from "@/lib/orders/table-presentation";
import { ApiError } from "@/types/api-error";
import { OrderListSkeleton } from "./order-list-skeleton";
import { TableOrderSheet } from "./table-order-sheet";

export function TableOrderList() {
  const [payment, setPayment] = useState<TablePayment | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [selected, setSelected] = useState<AdminTableOrder | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["table-orders", payment, debouncedSearch, page],
    queryFn: () => {
      const params = new URLSearchParams({ page: String(page), size: String(ORDERS_PAGE_SIZE) });
      if (debouncedSearch.trim()) params.set("search", debouncedSearch.trim());
      if (payment !== ALL_OPTIONS) params.set("payment", payment);
      return clientFetch<AdminTableOrderPage>(`/api/table-orders?${params.toString()}`);
    },
    placeholderData: keepPreviousData,
    refetchInterval: 15_000,
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <FilterBar
        search={
          <SearchField
            value={search}
            onChange={(value) => {
              setSearch(value);
              setPage(0);
            }}
            placeholder="Reference or restaurant"
            label="Search table orders"
          />
        }
        activeCount={(payment !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0)}
        onClear={() => {
          setPayment(ALL_OPTIONS);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} orders` : undefined}
      >
        <FilterSelect
          label="Payment"
          allLabel="All payments"
          value={payment}
          options={TABLE_PAYMENT_OPTIONS}
          onChange={(value) => {
            setPayment(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? <OrderListSkeleton /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && data.items.length === 0 ? (
        <EmptyState icon={Utensils} title="No table orders found" description="Nothing matches the current search and filter." />
      ) : null}

      {data && data.items.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Reference</TableHead>
                <TableHead>Restaurant</TableHead>
                <TableHead>Table</TableHead>
                <TableHead>Payment</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Total</TableHead>
                <TableHead className="text-right">Placed</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.items.map((found) => (
                <TableRow key={found.order.id} className="cursor-pointer" onClick={() => setSelected(found)}>
                  <TableCell className="font-medium">{found.order.reference}</TableCell>
                  <TableCell>
                    {found.businessName}
                    <span className="block text-xs text-muted-foreground">{found.locationName}</span>
                  </TableCell>
                  <TableCell>{found.tableNumber}</TableCell>
                  <TableCell>{tablePaymentLabel(found.order)}</TableCell>
                  <TableCell>
                    <Badge variant={tableOrderStatusVariant(found.order.status)}>{tableOrderStatusLabel(found.order.status)}</Badge>
                  </TableCell>
                  <TableCell className="text-right">{formatMoney(found.order.total)}</TableCell>
                  <TableCell className="text-right text-muted-foreground">{formatOrderTime(found.order.placedAt)}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {data && data.total > data.size ? (
        <PaginationBar page={page} size={data.size} total={data.total} onPageChange={setPage} />
      ) : null}

      <TableOrderSheet found={selected} onClose={() => setSelected(null)} />
    </div>
  );
}
