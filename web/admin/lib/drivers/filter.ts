import { isDateRangeActive, isWithinDateRange } from "@/lib/filters/date-range";
import type { DriverApplicationSummary } from "./driver-application-summary";
import type { DriverFilters } from "./driver-filters";

export function filterDrivers(items: DriverApplicationSummary[], filters: DriverFilters): DriverApplicationSummary[] {
  const term = filters.search.trim().toLowerCase();
  return items.filter(
    (item) =>
      (filters.status === "ALL" ? item.status !== "DELETED" : item.status === filters.status) &&
      (filters.application === "ALL" || item.submitted === (filters.application === "SUBMITTED")) &&
      (filters.city === "ALL" || item.city === filters.city) &&
      isWithinDateRange(item.createdAt, filters.registered) &&
      (term === "" || item.phoneNumber.includes(term) || (item.fullName ?? "").toLowerCase().includes(term)),
  );
}

export function driverStatusCounts(items: DriverApplicationSummary[]): Record<string, number> {
  const counts: Record<string, number> = { ALL: 0 };
  for (const item of items) {
    counts[item.status] = (counts[item.status] ?? 0) + 1;
    if (item.status !== "DELETED") counts.ALL += 1;
  }
  return counts;
}

export function driverCities(items: DriverApplicationSummary[]): string[] {
  return [...new Set(items.map((item) => item.city).filter((city): city is string => Boolean(city)))].sort((left, right) =>
    left.localeCompare(right),
  );
}

export function activeDriverFilterCount(filters: DriverFilters): number {
  return (
    (filters.status !== "ALL" ? 1 : 0) +
    (filters.application !== "ALL" ? 1 : 0) +
    (filters.city !== "ALL" ? 1 : 0) +
    (isDateRangeActive(filters.registered) ? 1 : 0) +
    (filters.search.trim() !== "" ? 1 : 0)
  );
}
