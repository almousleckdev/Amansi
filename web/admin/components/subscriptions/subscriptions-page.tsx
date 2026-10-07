"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { CalendarClock } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { RecordPaymentDialog } from "@/components/subscriptions/record-payment-dialog";
import { SubscriptionDetailSheet } from "@/components/subscriptions/subscription-detail-sheet";
import { SubscriptionStatusBadge } from "@/components/subscriptions/subscription-status-badge";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { formatFranc } from "@/lib/analytics/format";
import {
  SUBSCRIPTION_PAGE_SIZE,
  SUBSCRIPTION_STATUS_OPTIONS,
  formatSubscriptionDate,
} from "@/lib/subscriptions/presentation";
import { SUBSCRIPTIONS_KEY, fetchSubscriptions } from "@/lib/subscriptions/queries";
import type { Subscription } from "@/lib/subscriptions/subscription";
import type { SubscriptionStatus } from "@/lib/subscriptions/subscription-status";
import { ApiError } from "@/types/api-error";

export function SubscriptionsPage() {
  const { can } = useAuth();
  const canManage = can("SUBSCRIPTION_MANAGE");
  const [status, setStatus] = useState<SubscriptionStatus | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebouncedValue(search);
  const [page, setPage] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [paying, setPaying] = useState<Subscription | null>(null);

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: [...SUBSCRIPTIONS_KEY, status, debouncedSearch, page],
    queryFn: () => fetchSubscriptions({ status, search: debouncedSearch, page }),
    placeholderData: keepPreviousData,
  });

  const activeCount = (status !== ALL_OPTIONS ? 1 : 0) + (search.trim() !== "" ? 1 : 0);

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Subscriptions"
        description="Every restaurant pays a monthly subscription. A restaurant that has not paid three days after its due date is suspended automatically and is reactivated when you record its payment."
      />

      <FilterBar
        search={
          <SearchField
            value={search}
            onChange={(value) => {
              setSearch(value);
              setPage(0);
            }}
            placeholder="Restaurant name"
            label="Search restaurants"
          />
        }
        activeCount={activeCount}
        onClear={() => {
          setStatus(ALL_OPTIONS);
          setSearch("");
          setPage(0);
        }}
        summary={data ? `${data.total} restaurants` : undefined}
      >
        <FilterSelect
          label="Subscription"
          allLabel="All subscriptions"
          value={status}
          options={SUBSCRIPTION_STATUS_OPTIONS}
          onChange={(value) => {
            setStatus(value);
            setPage(0);
          }}
        />
      </FilterBar>

      {isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-12 w-full rounded-xl" />
          <Skeleton className="h-12 w-full rounded-xl" />
          <Skeleton className="h-12 w-full rounded-xl" />
        </div>
      ) : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data && data.items.length === 0 ? (
        <EmptyState icon={CalendarClock} title="No subscription found" description="Nothing matches the current filters." />
      ) : null}

      {data && data.items.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Restaurant</TableHead>
                <TableHead>Subscription</TableHead>
                <TableHead>Payment due</TableHead>
                <TableHead>Last payment</TableHead>
                <TableHead className="text-right">Monthly fee</TableHead>
                {canManage ? <TableHead className="text-right">Actions</TableHead> : null}
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.items.map((item) => (
                <TableRow key={item.businessId} className="cursor-pointer" onClick={() => setSelectedId(item.businessId)}>
                  <TableCell className="font-medium">
                    {item.businessName}
                    {item.suspendedForNonPayment ? (
                      <span className="block text-xs font-normal text-destructive">Suspended for non-payment</span>
                    ) : null}
                  </TableCell>
                  <TableCell>
                    <SubscriptionStatusBadge status={item.status} />
                  </TableCell>
                  <TableCell className="text-muted-foreground">{formatSubscriptionDate(item.dueAt)}</TableCell>
                  <TableCell className="text-muted-foreground">
                    {item.lastPaymentAt ? formatSubscriptionDate(item.lastPaymentAt) : "Never"}
                  </TableCell>
                  <TableCell className="text-right tabular-nums">{formatFranc(item.monthlyFee)}</TableCell>
                  {canManage ? (
                    <TableCell className="text-right" onClick={(event) => event.stopPropagation()}>
                      <Button size="sm" variant={item.status === "CURRENT" ? "outline" : "default"} onClick={() => setPaying(item)}>
                        Record payment
                      </Button>
                    </TableCell>
                  ) : null}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {data && data.total > SUBSCRIPTION_PAGE_SIZE ? (
        <PaginationBar page={page} size={SUBSCRIPTION_PAGE_SIZE} total={data.total} onPageChange={setPage} />
      ) : null}

      <SubscriptionDetailSheet businessId={selectedId} onClose={() => setSelectedId(null)} />
      {paying ? <RecordPaymentDialog subscription={paying} onClose={() => setPaying(null)} /> : null}
    </div>
  );
}
