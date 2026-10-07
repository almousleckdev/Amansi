import { isDateRangeActive, isWithinDateRange, type DateRange } from "@/lib/filters/date-range";
import type { BusinessStatus } from "./business-status";
import type { VendorApplicationSummary } from "./vendor-application-summary";

export type VendorFilters = {
  status: BusinessStatus | "ALL";
  businessType: string;
  submitted: DateRange;
  search: string;
};

export function filterVendors(items: VendorApplicationSummary[], filters: VendorFilters): VendorApplicationSummary[] {
  const term = filters.search.trim().toLowerCase();
  return items.filter(
    (item) =>
      (filters.status === "ALL" || item.status === filters.status) &&
      (filters.businessType === "ALL" || item.businessType === filters.businessType) &&
      isWithinDateRange(item.submittedAt, filters.submitted) &&
      (term === "" || item.displayName.toLowerCase().includes(term) || item.legalName.toLowerCase().includes(term)),
  );
}

export function vendorStatusCounts(items: VendorApplicationSummary[]): Record<string, number> {
  const counts: Record<string, number> = { ALL: items.length };
  for (const item of items) counts[item.status] = (counts[item.status] ?? 0) + 1;
  return counts;
}

export function activeVendorFilterCount(filters: VendorFilters): number {
  return (
    (filters.status !== "ALL" ? 1 : 0) +
    (filters.businessType !== "ALL" ? 1 : 0) + (isDateRangeActive(filters.submitted) ? 1 : 0) + (filters.search.trim() !== "" ? 1 : 0)
  );
}
