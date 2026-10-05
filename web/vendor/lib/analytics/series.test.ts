import { describe, expect, it } from "vitest";
import { busiestInsight, sparkValues, trendPoints } from "./series";
import type { Day } from "./types";

function day(date: string, foodSales: number): Day {
  return { date, orders: 1, foodSales, total: foodSales, refundedFoodSales: 0, deliveryFees: 0, serviceFees: 0, driverFees: 0 };
}

describe("trendPoints", () => {
  it("lines each day up with the same position of the previous period", () => {
    const points = trendPoints(
      [day("2026-09-24", 100), day("2026-09-25", 200)],
      [day("2026-09-22", 80), day("2026-09-23", 90)],
      (d) => d.foodSales,
    );

    expect(points).toEqual([
      { date: "2026-09-24", value: 100, previous: 80 },
      { date: "2026-09-25", value: 200, previous: 90 },
    ]);
  });

  it("has no previous values before the previous period has loaded", () => {
    const points = trendPoints([day("2026-09-24", 100)], undefined, (d) => d.foodSales);

    expect(points[0].previous).toBeUndefined();
  });

  it("leaves a day without a match empty", () => {
    const points = trendPoints([day("2026-09-24", 1), day("2026-09-25", 2)], [day("2026-09-22", 9)], (d) => d.foodSales);

    expect(points[1].previous).toBeUndefined();
  });
});

describe("sparkValues", () => {
  it("lists one value per day", () => {
    expect(sparkValues([day("a", 5), day("b", 7)], (d) => d.foodSales)).toEqual([5, 7]);
  });
});

describe("busiestInsight", () => {
  it("names the busiest day and hour", () => {
    expect(
      busiestInsight([
        { weekday: 4, hour: 10, orders: 3 },
        { weekday: 5, hour: 19, orders: 12 },
      ]),
    ).toBe("Your busiest hour was Friday 19:00: 12 orders.");
  });

  it("says nothing when there are no orders", () => {
    expect(busiestInsight([])).toBeNull();
    expect(busiestInsight([{ weekday: 1, hour: 1, orders: 0 }])).toBeNull();
  });

  it("uses the singular for one order", () => {
    expect(busiestInsight([{ weekday: 1, hour: 8, orders: 1 }])).toBe("Your busiest hour was Monday 08:00: 1 order.");
  });
});
