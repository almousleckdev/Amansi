import { clientFetch } from "@/lib/api/client";
import type { BookingAgenda } from "./booking-agenda";
import type { BookingCounts } from "./booking-counts";
import type { BookingPage } from "./booking-page";
import type { BookingView } from "./booking-view";
import type { FreeTime } from "./free-time";
import type { TableChoice } from "./table-choice";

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

export function buildAgendaPath(locationId: string, day: string | null): string {
  const params = new URLSearchParams({ locationId });
  if (day !== null) params.set("date", day);
  return `/api/bookings/agenda?${params.toString()}`;
}

export const fetchAgenda = (locationId: string, day: string | null) =>
  clientFetch<BookingAgenda>(buildAgendaPath(locationId, day));
export const fetchTableChoices = (bookingId: string) => clientFetch<TableChoice[]>(`/api/bookings/${bookingId}/tables`);

export function fetchFreeTimes(locationId: string, date: string, partySize: number) {
  const params = new URLSearchParams({ locationId, date, partySize: String(partySize) });
  return clientFetch<FreeTime[]>(`/api/bookings/free-times?${params.toString()}`);
}

export function fetchFreeTables(locationId: string, date: string, time: string, partySize: number) {
  const params = new URLSearchParams({ locationId, date, time, partySize: String(partySize) });
  return clientFetch<TableChoice[]>(`/api/bookings/free-tables?${params.toString()}`);
}
