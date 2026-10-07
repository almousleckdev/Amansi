import { describe, expect, it } from "vitest";
import { activeVendorFilterCount, filterVendors, vendorStatusCounts, type VendorFilters } from "./filter";
import type { VendorApplicationSummary } from "./vendor-application-summary";

function vendor(overrides: Partial<VendorApplicationSummary>): VendorApplicationSummary {
  return {
    id: "v",
    displayName: "Chez Awa",
    legalName: "Awa Traoré SARL",
    businessType: "RESTAURANT",
    status: "PENDING_REVIEW",
    submittedAt: "2026-09-10T09:00:00Z",
    ...overrides,
  } as VendorApplicationSummary;
}

const NONE: VendorFilters = { status: "ALL", businessType: "ALL", submitted: { from: "", to: "" }, search: "" };

const ITEMS = [
  vendor({ id: "1" }),
  vendor({ id: "2", displayName: "Bakery Kone", legalName: "Kone & Fils", businessType: "BAKERY_PATISSERIE", status: "ACTIVE", submittedAt: "2026-08-01T09:00:00Z" }),
  vendor({ id: "3", displayName: "Café Ségou", legalName: "Ségou Café", businessType: "COFFEE_SHOP", status: "ACTIVE", submittedAt: "2026-09-20T09:00:00Z" }),
];

describe("filterVendors", () => {
  it("returns everything with no filter", () => {
    expect(filterVendors(ITEMS, NONE)).toHaveLength(3);
  });

  it("combines status and business type", () => {
    const result = filterVendors(ITEMS, { ...NONE, status: "ACTIVE", businessType: "COFFEE_SHOP" });

    expect(result.map((item) => item.id)).toEqual(["3"]);
  });

  it("keeps vendors submitted inside the date range, both days included", () => {
    const result = filterVendors(ITEMS, { ...NONE, submitted: { from: "2026-09-10", to: "2026-09-20" } });

    expect(result.map((item) => item.id)).toEqual(["1", "3"]);
  });

  it("searches the display name and the legal name, ignoring case", () => {
    expect(filterVendors(ITEMS, { ...NONE, search: "kone" }).map((item) => item.id)).toEqual(["2"]);
    expect(filterVendors(ITEMS, { ...NONE, search: "SARL" }).map((item) => item.id)).toEqual(["1"]);
  });
});

describe("vendor counts", () => {
  it("counts every status and the total", () => {
    expect(vendorStatusCounts(ITEMS)).toEqual({ ALL: 3, PENDING_REVIEW: 1, ACTIVE: 2 });
  });

  it("counts every filter that is on, the status included", () => {
    expect(activeVendorFilterCount(NONE)).toBe(0);
    expect(
      activeVendorFilterCount({ status: "ACTIVE", businessType: "COFFEE_SHOP", submitted: { from: "2026-09-01", to: "" }, search: " x " }),
    ).toBe(4);
  });
});
