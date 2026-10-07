export type DateRange = { from: string; to: string };

export const EMPTY_DATE_RANGE: DateRange = { from: "", to: "" };

export function isDateRangeActive(range: DateRange): boolean {
  return range.from !== "" || range.to !== "";
}

export function isDateRangeValid(range: DateRange): boolean {
  return range.from === "" || range.to === "" || range.from <= range.to;
}

export function isWithinDateRange(iso: string, range: DateRange): boolean {
  const day = iso.slice(0, 10);
  return (range.from === "" || day >= range.from) && (range.to === "" || day <= range.to);
}
