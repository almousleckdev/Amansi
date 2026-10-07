import { describe, expect, it } from "vitest";
import { evenTicks, type TrendPoint } from "./trend-chart";

function points(count: number): TrendPoint[] {
  return Array.from({ length: count }, (_, index) => ({ date: `d${index}`, value: index }));
}

describe("evenTicks", () => {
  it("labels every day of a short period", () => {
    expect(evenTicks(points(5)).length).toBe(5);
  });

  it("labels about seven evenly spaced days of a long period", () => {
    const ticks = evenTicks(points(30));

    expect(ticks).toEqual(["d0", "d5", "d10", "d15", "d20", "d25"]);
  });

  it("always starts with the first day", () => {
    expect(evenTicks(points(90))[0]).toBe("d0");
  });

  it("has no ticks without data", () => {
    expect(evenTicks([])).toEqual([]);
  });
});
