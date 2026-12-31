import type { BookedTable } from "@/lib/bookings/booked-table";

export type DiningTable = BookedTable & { active: boolean };
