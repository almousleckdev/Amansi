import { describe, expect, it } from "vitest";
import { deliveryFeeBands, formatFcfa, formatPercent } from "./presentation";
import type { PricingRules } from "./pricing-rules";

const rules: PricingRules = {
  currency: "XOF",
  commissionBasisPoints: 1500,
  minimumOrder: 5000,
  driverFee: 0,
  tiers: [
    { untilMetersExclusive: 3000, fee: 500 },
    { untilMetersExclusive: 6000, fee: 1000 },
  ],
  ramp: { fromMeters: 6000, untilMetersExclusive: 16000, feeAtStart: 1500, feeAtEnd: 2000 },
  maxDeliveryMetersExclusive: 16000,
};

describe("settings presentation", () => {
  it("writes money and percentages for people", () => {
    expect(formatFcfa(10000)).toBe("10 000 FCFA");
    expect(formatPercent(1500)).toBe("15 %");
    expect(formatPercent(1250)).toBe("12.50 %");
  });

  it("lists the delivery fee bands up to the distance where delivery stops", () => {
    expect(deliveryFeeBands(rules)).toEqual([
      { range: "0 km to under 3 km", fee: "500 FCFA" },
      { range: "3 km to under 6 km", fee: "1 000 FCFA" },
      { range: "6 km to under 16 km", fee: "1 500 FCFA rising to 2 000 FCFA" },
      { range: "16 km and further", fee: "No delivery" },
    ]);
  });
});
