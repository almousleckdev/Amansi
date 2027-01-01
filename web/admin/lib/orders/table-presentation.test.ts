import { describe, expect, it } from "vitest";
import { tableOrderStatusLabel, tablePaymentLabel } from "./table-presentation";

describe("table order presentation", () => {
  it("does not say that a waiting cash order was paid", () => {
    expect(tableOrderStatusLabel("PLACED")).toBe("Waiting for the restaurant");
    expect(tableOrderStatusLabel("SERVED")).toBe("Served");
    expect(tableOrderStatusLabel("PREPARING")).toBe("Preparing");
  });

  it("says how the order is paid and whether the money came in", () => {
    expect(tablePaymentLabel({ payment: "CASH", paidAt: null })).toBe("Cash, not paid");
    expect(tablePaymentLabel({ payment: "APP", paidAt: "2027-01-01T20:00:00Z" })).toBe("In the app, paid");
  });
});
