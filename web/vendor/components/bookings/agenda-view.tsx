"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CalendarPlus } from "lucide-react";
import { AddBookingDialog } from "@/components/bookings/add-booking-dialog";
import { AgendaDay } from "@/components/bookings/agenda-day";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { ViewSelect } from "@/components/filters/view-select";
import { useAuth } from "@/components/providers/auth-provider";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { LOCATIONS_KEY, fetchLocations } from "@/lib/restaurant/queries";
import { ApiError } from "@/types/api-error";

export function AgendaView({ onSelect }: { onSelect: (booking: VendorBooking) => void }) {
  const [locationId, setLocationId] = useState<string | null>(null);
  const [day, setDay] = useState<string | null>(null);
  const [adding, setAdding] = useState(false);
  const { can } = useAuth();
  const locations = useQuery({ queryKey: LOCATIONS_KEY, queryFn: fetchLocations });

  if (locations.isLoading) {
    return <Skeleton className="h-40 w-full rounded-xl" />;
  }
  if (locations.isError) {
    return (
      <ErrorState
        message={locations.error instanceof ApiError ? locations.error.message : undefined}
        onRetry={() => void locations.refetch()}
      />
    );
  }

  const all = locations.data ?? [];
  const selectedId = locationId ?? all[0]?.id;
  if (selectedId === undefined) {
    return <EmptyState title="No locations" description="Add a location first." />;
  }

  return (
    <>
      {all.length > 1 ? (
        <ViewSelect
          label="Location"
          value={selectedId}
          options={all.map((location) => ({ value: location.id, label: location.name }))}
          onChange={setLocationId}
        />
      ) : null}
      {can("BOOKING_UPDATE") ? (
        <Button type="button" size="sm" className="self-start" onClick={() => setAdding(true)}>
          <CalendarPlus className="size-4" />
          Add a booking
        </Button>
      ) : null}
      {adding ? (
        <AddBookingDialog
          locationId={selectedId}
          initialDay={day}
          onAdded={setDay}
          onClose={() => setAdding(false)}
        />
      ) : null}
      <AgendaDay locationId={selectedId} day={day} onDayChange={setDay} onSelect={onSelect} />
    </>
  );
}
