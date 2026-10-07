import { Badge } from "@/components/ui/badge";
import { BOOKING_STATUS_LABELS, bookingStatusVariant } from "@/lib/bookings/status";
import type { BookingStatus } from "@/lib/bookings/booking-status";

export function BookingStatusBadge({ status }: { status: BookingStatus }) {
  return <Badge variant={bookingStatusVariant(status)}>{BOOKING_STATUS_LABELS[status]}</Badge>;
}
