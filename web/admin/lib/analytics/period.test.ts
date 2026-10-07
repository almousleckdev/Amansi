import { describe, expect, it } from "vitest";
import { addDays, formatPeriod, isValidPeriod, matchingPreset, periodDays, periodQuery, presetPeriod, previousPeriod } from "./period-dates";

const NOW = new Date("2026-09-26T15:30:00Z");

describe("period presets", () => {
  it("ends today and starts the right number of days earlier", () => {
    expect(presetPeriod("7d", NOW)).toEqual({ from: "2026-09-20", to: "2026-09-26" });
    expect(presetPeriod("30d", NOW)).toEqual({ from: "2026-08-28", to: "2026-09-26" });
    expect(presetPeriod("90d", NOW)).toEqual({ from: "2026-06-29", to: "2026-09-26" });
  });

  it("starts the month on its first day", () => {
    expect(presetPeriod("month", NOW)).toEqual({ from: "2026-09-01", to: "2026-09-26" });
  });

  it("counts days inclusively", () => {
    expect(periodDays({ from: "2026-09-20", to: "2026-09-26" })).toBe(7);
    expect(periodDays({ from: "2026-09-26", to: "2026-09-26" })).toBe(1);
  });

  it("recognizes a preset and treats anything else as custom", () => {
    expect(matchingPreset(presetPeriod("30d", NOW), NOW)).toBe("30d");
    expect(matchingPreset({ from: "2026-09-01", to: "2026-09-10" }, NOW)).toBe("custom");
  });
});

describe("previous period", () => {
  it("is as long as the period and ends the day before it", () => {
    expect(previousPeriod({ from: "2026-09-20", to: "2026-09-26" })).toEqual({ from: "2026-09-13", to: "2026-09-19" });
  });

  it("crosses a month boundary", () => {
    expect(previousPeriod({ from: "2026-09-01", to: "2026-09-10" })).toEqual({ from: "2026-08-22", to: "2026-08-31" });
  });
});

describe("validation", () => {
  it("accepts up to 366 days", () => {
    expect(isValidPeriod({ from: "2026-01-01", to: "2026-12-31" })).toBe(true);
    expect(isValidPeriod({ from: "2025-09-01", to: "2026-09-26" })).toBe(false);
  });

  it("rejects an end before the start", () => {
    expect(isValidPeriod({ from: "2026-09-26", to: "2026-09-20" })).toBe(false);
  });

  it("rejects an empty date", () => {
    expect(isValidPeriod({ from: "", to: "2026-09-20" })).toBe(false);
  });
});

describe("formatting", () => {
  it("adds days across months", () => {
    expect(addDays("2026-09-30", 1)).toBe("2026-10-01");
    expect(addDays("2026-03-01", -1)).toBe("2026-02-28");
  });

  it("writes a range once for the year", () => {
    expect(formatPeriod({ from: "2026-09-20", to: "2026-09-26" })).toBe("20 Sept – 26 Sept 2026");
  });

  it("writes both years when they differ", () => {
    expect(formatPeriod({ from: "2025-12-20", to: "2026-01-05" })).toBe("20 Dec 2025 – 5 Jan 2026");
  });

  it("writes one day once", () => {
    expect(formatPeriod({ from: "2026-09-26", to: "2026-09-26" })).toBe("26 Sept 2026");
  });

  it("builds the query string", () => {
    expect(periodQuery({ from: "2026-09-20", to: "2026-09-26" })).toBe("from=2026-09-20&to=2026-09-26");
  });
});
