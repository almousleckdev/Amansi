import { describe, expect, it } from "vitest";
import { deliveriesPath, statusesOf } from "./queries";
import { formatAge, deliveryNeedsRider } from "./presentation";

describe("deliveriesPath", () => {
  it("repeats the status for every status in the group", () => {
    expect(deliveriesPath(statusesOf("ATTENTION"), 0)).toBe("/api/deliveries?page=0&size=20&status=UNASSIGNED&status=DISPATCH_FAILED");
  });

  it("asks for every status when no group is chosen", () => {
    expect(deliveriesPath(statusesOf("ALL"), 2, 100)).toBe("/api/deliveries?page=2&size=100");
  });
});

describe("presentation", () => {
  it("only a delivery without a rider needs one", () => {
    expect(deliveryNeedsRider("UNASSIGNED")).toBe(true);
    expect(deliveryNeedsRider("DISPATCH_FAILED")).toBe(true);
    expect(deliveryNeedsRider("ASSIGNED")).toBe(false);
  });

  it("writes an age in minutes, then hours", () => {
    expect(formatAge(0)).toBe("just now");
    expect(formatAge(12)).toBe("12 min");
    expect(formatAge(135)).toBe("2 h 15 min");
  });
});
