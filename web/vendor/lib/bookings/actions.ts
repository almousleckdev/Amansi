import { clientFetch } from "@/lib/api/client";
import { actionRequiresReason } from "./status";
import type { BookingAction, VendorBooking } from "./types";

export function runBookingAction(bookingId: string, action: BookingAction, reason?: string): Promise<VendorBooking> {
  return clientFetch<VendorBooking>(`/api/bookings/${bookingId}/${action}`, {
    method: "POST",
    body: actionRequiresReason(action) ? { reason } : undefined,
  });
}
