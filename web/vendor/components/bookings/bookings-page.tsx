"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CalendarCheck, RefreshCw } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { BookingDetailSheet } from "@/components/bookings/booking-detail-sheet";
import { BookingList } from "@/components/bookings/booking-list";
import { FilterBar } from "@/components/filters/filter-bar";
import { ViewSelect } from "@/components/filters/view-select";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import {
  BOOKINGS_KEY,
  BOOKINGS_REFETCH_INTERVAL_MS,
  BOOKING_COUNTS_KEY,
  fetchBookingCounts,
  fetchBookings,
} from "@/lib/bookings/queries";
import { BOOKING_VIEWS, BOOKING_VIEW_LABELS } from "@/lib/bookings/status";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { ApiError } from "@/types/api-error";

const PAGE_SIZE = 20;

const EMPTY_COPY = {
  REQUESTS: { title: "No requests", description: "New table requests will appear here." },
  UPCOMING: { title: "No upcoming bookings", description: "Bookings you accept will appear here." },
  HISTORY: { title: "No past bookings", description: "Past, declined and cancelled bookings will appear here." },
} as const;

export function BookingsPage() {
  const [activeView, setActiveView] = useState(0);
  const [page, setPage] = useState(0);
  const [selected, setSelected] = useState<VendorBooking | null>(null);
  const view = BOOKING_VIEWS[activeView];

  const bookingsQuery = useQuery({
    queryKey: [...BOOKINGS_KEY, view, page],
    queryFn: () => fetchBookings({ view, page, size: PAGE_SIZE }),
    refetchInterval: BOOKINGS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });
  const countsQuery = useQuery({
    queryKey: BOOKING_COUNTS_KEY,
    queryFn: fetchBookingCounts,
    refetchInterval: BOOKINGS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });

  const bookings = bookingsQuery.data?.items ?? [];
  const total = bookingsQuery.data?.total ?? 0;
  const pageIsPastTheEnd = bookingsQuery.isSuccess && page > 0 && total > 0 && bookings.length === 0;

  if (pageIsPastTheEnd) {
    setPage(Math.min(page - 1, Math.ceil(total / PAGE_SIZE) - 1));
  }

  function handleViewChange(index: number) {
    setActiveView(index);
    setPage(0);
  }

  function handleRefresh() {
    void bookingsQuery.refetch();
    void countsQuery.refetch();
  }

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Bookings"
        description="Table requests from customers. Nothing is paid in advance."
        actions={
          <Button variant="outline" size="sm" onClick={handleRefresh}>
            <RefreshCw className="size-4" />
            Refresh
          </Button>
        }
      />

      <FilterBar activeCount={0} onClear={() => undefined}>
        <ViewSelect
          label="Show"
          value={view}
          options={BOOKING_VIEWS.map((each) => ({
            value: each,
            label: BOOKING_VIEW_LABELS[each],
            count: countsQuery.data?.[each] ?? 0,
          }))}
          onChange={(value) => handleViewChange(BOOKING_VIEWS.indexOf(value))}
        />
      </FilterBar>

      {bookingsQuery.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
        </div>
      ) : null}

      {bookingsQuery.isError ? (
        <ErrorState
          message={bookingsQuery.error instanceof ApiError ? bookingsQuery.error.message : undefined}
          onRetry={() => void bookingsQuery.refetch()}
        />
      ) : null}

      {bookingsQuery.isSuccess && bookings.length === 0 && !pageIsPastTheEnd ? (
        <EmptyState icon={CalendarCheck} title={EMPTY_COPY[view].title} description={EMPTY_COPY[view].description} />
      ) : null}

      {bookingsQuery.isSuccess && bookings.length > 0 ? (
        <>
          <BookingList bookings={bookings} onSelect={setSelected} />
          <PaginationBar page={page} size={PAGE_SIZE} total={total} onPageChange={setPage} />
        </>
      ) : null}

      <BookingDetailSheet booking={selected} onClose={() => setSelected(null)} />
    </div>
  );
}
