"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { clientFetch } from "@/lib/api/client";
import { LOCATIONS_KEY } from "@/lib/restaurant/queries";
import type { RestaurantLocation } from "@/lib/restaurant/restaurant-location";
import { ApiError } from "@/types/api-error";

export const MAX_BOOKING_CAPACITY = 500;

type BookingCapacityControlProps = {
  location: RestaurantLocation;
  canManage: boolean;
};

export function describeBookingCapacity(capacity: number): string {
  return capacity > 0 ? `Seats ${capacity} guests per hour for bookings` : "Not taking table bookings";
}

export function isValidCapacity(value: string): boolean {
  if (!/^\d+$/.test(value)) return false;
  const capacity = Number(value);
  return capacity >= 0 && capacity <= MAX_BOOKING_CAPACITY;
}

export function BookingCapacityControl({ location, canManage }: BookingCapacityControlProps) {
  const queryClient = useQueryClient();
  const [value, setValue] = useState(String(location.bookingCapacityPerSlot));

  const mutation = useMutation({
    mutationFn: (capacityPerSlot: number) =>
      clientFetch(`/api/restaurant/locations/${location.id}/booking-capacity`, {
        method: "PUT",
        body: { capacityPerSlot },
      }),
    onSuccess: async () => {
      toast.success("Booking capacity updated.");
      await queryClient.invalidateQueries({ queryKey: LOCATIONS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the booking capacity."),
  });

  if (!canManage) {
    return <p className="text-xs text-muted-foreground">{describeBookingCapacity(location.bookingCapacityPerSlot)}</p>;
  }

  const changed = value !== String(location.bookingCapacityPerSlot);
  const valid = isValidCapacity(value);

  return (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={`capacity-${location.id}`} className="text-xs">
        Guests per hour for table bookings (0 turns bookings off)
      </Label>
      <div className="flex gap-2">
        <Input
          id={`capacity-${location.id}`}
          inputMode="numeric"
          className="h-9 w-28"
          value={value}
          aria-invalid={!valid}
          onChange={(event) => setValue(event.target.value.trim())}
        />
        <Button
          type="button"
          size="sm"
          variant="outline"
          disabled={!changed || !valid || mutation.isPending}
          onClick={() => mutation.mutate(Number(value))}
        >
          {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
          Save
        </Button>
      </div>
      {!valid ? <p className="text-xs text-destructive">Enter a whole number from 0 to {MAX_BOOKING_CAPACITY}.</p> : null}
    </div>
  );
}
