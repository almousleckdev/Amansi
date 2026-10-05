import { describe, expect, it } from "vitest";
import { deltaBetween, formatAxisFranc, formatDecimal, formatDelta, formatFranc, formatNumber, formatPercent } from "./format";

describe("money and numbers", () => {
  it("groups thousands with a plain space and ends with FCFA", () => {
    expect(formatFranc(9425)).toBe("9 425 FCFA");
    expect(formatFranc(1234567)).toBe("1 234 567 FCFA");
    expect(formatFranc(0)).toBe("0 FCFA");
  });

  it("shortens axis amounts without a currency", () => {
    expect(formatAxisFranc(0)).toBe("0");
    expect(formatAxisFranc(950)).toBe("950");
    expect(formatAxisFranc(24500)).toBe("25 k");
    expect(formatAxisFranc(2_400_000)).toBe("2,4 M");
  });

  it("writes decimals with a comma", () => {
    expect(formatDecimal(1.3333, 1)).toBe("1,3");
    expect(formatNumber(1500)).toBe("1 500");
  });

  it("writes a ratio as a percent", () => {
    expect(formatPercent(0.256)).toBe("26%");
    expect(formatPercent(0.0521, 1)).toBe("5,2%");
  });
});

describe("deltaBetween", () => {
  it("is nothing when both periods are empty", () => {
    expect(deltaBetween(0, 0)).toBeNull();
  });

  it("is new when there was nothing before", () => {
    expect(deltaBetween(50, 0)).toEqual({ kind: "new", percent: 0 });
  });

  it("measures growth and decline", () => {
    expect(deltaBetween(150, 100)).toEqual({ kind: "up", percent: 50 });
    expect(deltaBetween(75, 100)).toEqual({ kind: "down", percent: 25 });
  });

  it("calls tiny changes flat", () => {
    expect(deltaBetween(1001, 1000)).toEqual({ kind: "flat", percent: 0 });
  });

  it("goes to zero as a full decline", () => {
    expect(deltaBetween(0, 40)).toEqual({ kind: "down", percent: 100 });
  });
});

describe("formatDelta", () => {
  it("keeps a decimal for small changes", () => {
    expect(formatDelta({ kind: "up", percent: 4.26 })).toBe("4,3%");
  });

  it("drops the decimal for big changes", () => {
    expect(formatDelta({ kind: "down", percent: 42.4 })).toBe("42%");
  });

  it("uses words for new and flat", () => {
    expect(formatDelta({ kind: "new", percent: 0 })).toBe("New");
    expect(formatDelta({ kind: "flat", percent: 0 })).toBe("No change");
  });
});
