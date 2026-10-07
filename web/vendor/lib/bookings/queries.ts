import { clientFetch } from "@/lib/api/client";
import type { BookingCounts } from "./booking-counts";
import type { BookingPage } from "./booking-page";
import type { BookingView } from "./booking-view";

export const BOOKINGS_KEY = ["bookings"] as const;
export const BOOKING_COUNTS_KEY = ["bookings", "counts"] as const;
export const BOOKINGS_REFETCH_INTERVAL_MS = 30_000;

export type BookingsQuery = { view: BookingView; page: number; size: number };

export function buildBookingsPath({ view, page, size }: BookingsQuery): string {
  const params = new URLSearchParams({ view, page: String(page), size: String(size) });
  return `/api/bookings?${params.toString()}`;
}

export const fetchBookings = (query: BookingsQuery) => clientFetch<BookingPage>(buildBookingsPath(query));
export const fetchBookingCounts = () => clientFetch<BookingCounts>("/api/bookings/counts");
