import { Phone, Users } from "lucide-react";
import { BookingDishes } from "@/components/bookings/booking-dishes";
import { BookingStatusBadge } from "@/components/bookings/booking-status-badge";
import { describePurpose, phoneOf } from "@/lib/bookings/client-words";
import { bookingStub } from "@/lib/bookings/stub";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";
import { cn } from "@/lib/utils";

type BookingCardProps = {
  booking: VendorBooking;
  onSelect: (booking: VendorBooking) => void;
};

export function BookingCard({ booking, onSelect }: BookingCardProps) {
  const stub = bookingStub(booking.startsAt);
  const awaitingAnswer = booking.status === "PENDING";

  return (
    <button
      type="button"
      onClick={() => onSelect(booking)}
      aria-label={`Open booking on ${stub.weekday} ${stub.day} ${stub.month} at ${stub.time}`}
      className={cn(
        "flex overflow-hidden rounded-2xl border bg-card text-left shadow-xs outline-none transition-shadow hover:shadow-md focus-visible:ring-[3px] focus-visible:ring-ring/50",
        awaitingAnswer && "border-attention/60",
      )}
    >
      <span
        className={cn(
          "flex w-24 shrink-0 flex-col items-center justify-center gap-0.5 border-r border-dashed px-3 py-4 text-center",
          awaitingAnswer ? "bg-attention-soft text-attention-foreground" : "bg-muted/60",
        )}
      >
        <span className="text-xs font-medium uppercase tracking-wide text-muted-foreground">{stub.weekday}</span>
        <span className="font-display text-3xl font-semibold leading-none tabular-nums">{stub.day}</span>
        <span className="text-xs font-medium uppercase tracking-wide text-muted-foreground">{stub.month}</span>
        <span className="mt-1.5 font-mono text-sm font-medium tabular-nums">{stub.time}</span>
      </span>

      <span className="flex min-w-0 flex-1 flex-col gap-3 p-4">
        <span className="flex items-start justify-between gap-3">
          <span className="min-w-0">
            <span className="flex items-center gap-1.5 font-display text-lg font-semibold">
              <Users className="size-4 text-muted-foreground" aria-hidden />
              {booking.partySize}
              <span className="sr-only">guests</span>
            </span>
            <span className="block truncate text-xs text-muted-foreground">
              {describePurpose(booking)} · {booking.locationName}
            </span>
          </span>
          <BookingStatusBadge booking={booking} />
        </span>

        <span className="flex items-center justify-between gap-3">
          <span className="flex items-center gap-1.5 text-sm">
            <Phone className="size-3.5 text-muted-foreground" aria-hidden />
            {booking.customer?.name ? `${booking.customer.name} · ${phoneOf(booking)}` : phoneOf(booking)}
          </span>
          <BookingDishes items={booking.items} />
        </span>
      </span>
    </button>
  );
}
