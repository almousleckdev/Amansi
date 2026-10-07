import { describe, expect, it } from "vitest";
import { respondFractionLeft } from "@/lib/orders/respond-window";

const START = "2026-09-26T12:00:00Z";
const END = "2026-09-26T12:10:00Z";

describe("respondFractionLeft", () => {
  it("is full when the customer has just paid", () => {
    expect(respondFractionLeft(START, END, new Date(START).getTime())).toBe(1);
  });

  it("drains in proportion to the time that passed", () => {
    expect(respondFractionLeft(START, END, new Date("2026-09-26T12:07:30Z").getTime())).toBeCloseTo(0.25);
  });

  it("never goes below empty or above full", () => {
    expect(respondFractionLeft(START, END, new Date("2026-09-26T13:00:00Z").getTime())).toBe(0);
    expect(respondFractionLeft(START, END, new Date("2026-09-26T11:00:00Z").getTime())).toBe(1);
  });

  it("is empty for a window without length", () => {
    expect(respondFractionLeft(START, START, new Date(START).getTime())).toBe(0);
  });
});
