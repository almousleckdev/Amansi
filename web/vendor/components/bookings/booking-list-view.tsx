"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CalendarCheck } from "lucide-react";
import { BookingList } from "@/components/bookings/booking-list";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { Skeleton } from "@/components/ui/skeleton";
import { BOOKINGS_KEY, BOOKINGS_REFETCH_INTERVAL_MS, fetchBookings } from "@/lib/bookings/queries";
import type { BookingView } from "@/lib/bookings/booking-view";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { ApiError } from "@/types/api-error";

const PAGE_SIZE = 20;

const EMPTY_COPY: Record<BookingView, { title: string; description: string }> = {
  REQUESTS: { title: "No requests", description: "New table requests will appear here." },
  UPCOMING: { title: "No upcoming bookings", description: "Bookings you accept will appear here." },
  HISTORY: { title: "No past bookings", description: "Past, declined and cancelled bookings will appear here." },
};

type BookingListViewProps = { view: BookingView; onSelect: (booking: VendorBooking) => void };

export function BookingListView({ view, onSelect }: BookingListViewProps) {
  const [page, setPage] = useState(0);
  const bookingsQuery = useQuery({
    queryKey: [...BOOKINGS_KEY, view, page],
    queryFn: () => fetchBookings({ view, page, size: PAGE_SIZE }),
    refetchInterval: BOOKINGS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });

  const bookings = bookingsQuery.data?.items ?? [];
  const total = bookingsQuery.data?.total ?? 0;
  const pageIsPastTheEnd = bookingsQuery.isSuccess && page > 0 && total > 0 && bookings.length === 0;

  if (pageIsPastTheEnd) {
    setPage(Math.min(page - 1, Math.ceil(total / PAGE_SIZE) - 1));
  }

  return (
    <>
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
          <BookingList bookings={bookings} onSelect={onSelect} />
          <PaginationBar page={page} size={PAGE_SIZE} total={total} onPageChange={setPage} />
        </>
      ) : null}
    </>
  );
}
