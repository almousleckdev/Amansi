import { clientFetch } from "@/lib/api/client";
import { actionRequiresReason } from "./status";
import type { BookingAction } from "./booking-action";
import type { VendorBooking } from "./vendor-booking";

export function runBookingAction(bookingId: string, action: BookingAction, reason?: string): Promise<VendorBooking> {
  return clientFetch<VendorBooking>(`/api/bookings/${bookingId}/${action}`, {
    method: "POST",
    body: actionRequiresReason(action) ? { reason } : undefined,
  });
}
