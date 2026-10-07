import { describe, expect, it } from "vitest";
import { EMPTY_DATE_RANGE, isDateRangeActive, isDateRangeValid, isWithinDateRange } from "@/lib/filters/date-range";

describe("date range", () => {
  it("is inactive until a bound is chosen", () => {
    expect(isDateRangeActive(EMPTY_DATE_RANGE)).toBe(false);
    expect(isDateRangeActive({ from: "2026-09-01", to: "" })).toBe(true);
  });

  it("rejects a range that ends before it starts", () => {
    expect(isDateRangeValid({ from: "2026-09-05", to: "2026-09-01" })).toBe(false);
    expect(isDateRangeValid({ from: "2026-09-05", to: "" })).toBe(true);
  });

  it("includes both the first and the last day", () => {
    const range = { from: "2026-09-02", to: "2026-09-03" };

    expect(isWithinDateRange("2026-09-01T23:59:00Z", range)).toBe(false);
    expect(isWithinDateRange("2026-09-02T00:00:00Z", range)).toBe(true);
    expect(isWithinDateRange("2026-09-03T23:59:59Z", range)).toBe(true);
    expect(isWithinDateRange("2026-09-04T00:00:00Z", range)).toBe(false);
  });

  it("lets everything through when no bound is set", () => {
    expect(isWithinDateRange("2020-01-01T00:00:00Z", EMPTY_DATE_RANGE)).toBe(true);
  });
});
