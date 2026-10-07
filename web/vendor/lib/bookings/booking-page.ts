import type { VendorBooking } from "./vendor-booking";

export type BookingPage = { items: VendorBooking[]; page: number; size: number; total: number };
