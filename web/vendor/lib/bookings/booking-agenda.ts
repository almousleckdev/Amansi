import type { VendorBooking } from "./vendor-booking";

export type BookingAgenda = { date: string; seats: number; bookedDays: string[]; bookings: VendorBooking[] };
