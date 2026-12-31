import type { BookedTable } from "./booked-table";

export type TableChoice = BookedTable & { free: boolean; proposed: boolean };
