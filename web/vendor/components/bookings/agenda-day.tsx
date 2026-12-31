"use client";

import { useQuery } from "@tanstack/react-query";
import { CalendarCheck } from "lucide-react";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { AgendaRow } from "@/components/bookings/agenda-row";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDay } from "@/lib/bookings/day";
import { BOOKINGS_KEY, BOOKINGS_REFETCH_INTERVAL_MS, fetchAgenda } from "@/lib/bookings/queries";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { ApiError } from "@/types/api-error";

type AgendaDayProps = {
  locationId: string;
  day: string | null;
  onDayChange: (day: string) => void;
  onSelect: (booking: VendorBooking) => void;
};

export function AgendaDay({ locationId, day, onDayChange, onSelect }: AgendaDayProps) {
  const agenda = useQuery({
    queryKey: [...BOOKINGS_KEY, "agenda", locationId, day],
    queryFn: () => fetchAgenda(locationId, day),
    refetchInterval: BOOKINGS_REFETCH_INTERVAL_MS,
    refetchOnWindowFocus: true,
  });
  const shownDay = day ?? agenda.data?.date ?? "";
  const bookings = agenda.data?.bookings ?? [];
  const guests = bookings
    .filter((booking) => booking.attendance !== "NO_SHOW")
    .reduce((total, booking) => total + booking.partySize, 0);

  return (
    <>
      <div className="flex flex-wrap items-end gap-2">
        <div className="flex flex-col gap-1">
          <Label htmlFor="agenda-day" className="text-xs text-muted-foreground">
            Day
          </Label>
          <Input
            id="agenda-day"
            type="date"
            className="w-44 bg-card"
            value={shownDay}
            onChange={(event) => event.target.value && onDayChange(event.target.value)}
          />
        </div>
        {(agenda.data?.bookedDays ?? []).map((booked) => (
          <Button
            key={booked}
            type="button"
            size="sm"
            variant={booked === shownDay ? "default" : "outline"}
            onClick={() => onDayChange(booked)}
          >
            {formatDay(booked)}
          </Button>
        ))}
      </div>

      {agenda.isLoading ? <Skeleton className="h-40 w-full rounded-xl" /> : null}

      {agenda.isError ? (
        <ErrorState
          message={agenda.error instanceof ApiError ? agenda.error.message : undefined}
          onRetry={() => void agenda.refetch()}
        />
      ) : null}

      {agenda.isSuccess && bookings.length === 0 ? (
        <EmptyState
          icon={CalendarCheck}
          title="No bookings that day"
          description="Days with bookings are listed next to the date."
        />
      ) : null}

      {bookings.length > 0 ? (
        <section aria-label="Bookings of the day" className="flex flex-col gap-2">
          <p className="text-sm text-muted-foreground">
            {bookings.length} {bookings.length === 1 ? "booking" : "bookings"}, {guests} {guests === 1 ? "guest" : "guests"}
            {agenda.data && agenda.data.seats > 0 ? ` over the day, ${agenda.data.seats} seats` : ""}
          </p>
          <div className="divide-y overflow-hidden rounded-2xl border bg-card">
            {bookings.map((booking) => (
              <AgendaRow key={booking.id} booking={booking} onSelect={onSelect} />
            ))}
          </div>
        </section>
      ) : null}
    </>
  );
}
