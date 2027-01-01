import { clientFetch } from "@/lib/api/client";
import type { TableMove } from "./table-move";
import type { AttendanceAction } from "./attendance-action";
import type { BookingAction } from "./booking-action";
import type { GuestBooking } from "./guest-booking";
import type { VendorBooking } from "./vendor-booking";

const ATTENDANCE_REQUESTS: Record<AttendanceAction, { method: "POST" | "DELETE"; path: string }> = {
  ARRIVED: { method: "POST", path: "arrived" },
  NO_SHOW: { method: "POST", path: "no-show" },
  LEFT: { method: "POST", path: "left" },
  CLEAR: { method: "DELETE", path: "attendance" },
};

export function refuseBooking(
  bookingId: string,
  action: Exclude<BookingAction, "accept">,
  reason?: string,
): Promise<VendorBooking> {
  return clientFetch<VendorBooking>(`/api/bookings/${bookingId}/${action}`, { method: "POST", body: { reason } });
}

export function acceptBooking(bookingId: string, tableIds: string[] | null): Promise<VendorBooking> {
  return clientFetch<VendorBooking>(`/api/bookings/${bookingId}/accept`, {
    method: "POST",
    body: tableIds === null ? undefined : { tableIds },
  });
}

export function moveBooking(bookingId: string, move: TableMove): Promise<VendorBooking> {
  return clientFetch<VendorBooking>(`/api/bookings/${bookingId}/tables`, { method: "PUT", body: move });
}

export function recordAttendance(bookingId: string, action: AttendanceAction): Promise<VendorBooking> {
  const { method, path } = ATTENDANCE_REQUESTS[action];
  return clientFetch<VendorBooking>(`/api/bookings/${bookingId}/${path}`, { method });
}

export function addBooking(booking: GuestBooking): Promise<VendorBooking> {
  return clientFetch<VendorBooking>("/api/bookings", { method: "POST", body: booking });
}
