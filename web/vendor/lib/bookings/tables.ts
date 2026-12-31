import type { BookedTable } from "./booked-table";

export function describeTable({ number, seats, area }: BookedTable): string {
  return [`Table ${number}`, seats === 1 ? "1 seat" : `${seats} seats`, area].filter(Boolean).join(" · ");
}

export function listTables(tables: BookedTable[]): string {
  return tables.map(({ number }) => `Table ${number}`).join(", ");
}

export function seatsOf(tables: Pick<BookedTable, "seats">[]): number {
  return tables.reduce((total, { seats }) => total + seats, 0);
}
