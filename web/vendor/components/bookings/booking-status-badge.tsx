import { Badge } from "@/components/ui/badge";
import { BOOKING_STATUS_LABELS, bookingStatusVariant } from "@/lib/bookings/status";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

export function BookingStatusBadge({ booking }: { booking: Pick<VendorBooking, "status" | "unanswered"> }) {
  return (
    <Badge variant={bookingStatusVariant(booking.status)}>
      {booking.unanswered ? "Not answered" : BOOKING_STATUS_LABELS[booking.status]}
    </Badge>
  );
}
