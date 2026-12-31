"use client";

import { useState } from "react";
import Link from "next/link";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { RefreshCw, SlidersHorizontal } from "lucide-react";
import { AgendaView } from "@/components/bookings/agenda-view";
import { BookingDetailSheet } from "@/components/bookings/booking-detail-sheet";
import { BookingListView } from "@/components/bookings/booking-list-view";
import { FilterBar } from "@/components/filters/filter-bar";
import { ViewSelect } from "@/components/filters/view-select";
import { PageHeader } from "@/components/layout/page-header";
import { useAuth } from "@/components/providers/auth-provider";
import { Button } from "@/components/ui/button";
import { BOOKINGS_KEY, BOOKINGS_REFETCH_INTERVAL_MS, BOOKING_COUNTS_KEY, fetchBookingCounts } from "@/lib/bookings/queries";
import { BOOKING_TABS, BOOKING_TAB_LABELS } from "@/lib/bookings/status";
import type { BookingTab } from "@/lib/bookings/booking-tab";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

export function BookingsPage() {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [tab, setTab] = useState<BookingTab>("REQUESTS");
  const [selected, setSelected] = useState<VendorBooking | null>(null);

  const countsQuery = useQuery({
    queryKey: BOOKING_COUNTS_KEY,
    queryFn: fetchBookingCounts,
    refetchInterval: BOOKINGS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Bookings"
        description="Table requests from customers. Nothing is paid in advance."
        actions={
          <>
            {can("LOCATION_MANAGE") ? (
              <Button variant="outline" size="sm" asChild>
                <Link href="/restaurant/locations">
                  <SlidersHorizontal className="size-4" />
                  Tables and rules
                </Link>
              </Button>
            ) : null}
            <Button
              variant="outline"
              size="sm"
              onClick={() => void queryClient.invalidateQueries({ queryKey: BOOKINGS_KEY })}
            >
              <RefreshCw className="size-4" />
              Refresh
            </Button>
          </>
        }
      />

      <FilterBar activeCount={0} onClear={() => undefined}>
        <ViewSelect
          label="Show"
          value={tab}
          options={BOOKING_TABS.map((each) => ({
            value: each,
            label: BOOKING_TAB_LABELS[each],
            count: each === "AGENDA" ? undefined : (countsQuery.data?.[each] ?? 0),
          }))}
          onChange={setTab}
        />
      </FilterBar>

      {tab === "AGENDA" ? (
        <AgendaView onSelect={setSelected} />
      ) : (
        <BookingListView key={tab} view={tab} onSelect={setSelected} />
      )}

      <BookingDetailSheet
        key={selected?.id}
        booking={selected}
        onChanged={setSelected}
        onClose={() => setSelected(null)}
      />
    </div>
  );
}
