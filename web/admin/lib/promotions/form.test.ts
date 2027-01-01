import { describe, expect, it } from "vitest";
import { campaignProblem } from "./campaign-body";
import { feastBody, feastProblem, couponBody, couponProblem, promotionBody, promotionProblem, valueFromInput, valueToInput } from "./form";
import { type CouponForm } from "./coupon-form";
import { type PromotionForm } from "./promotion-form";

const window = { validFrom: "2026-10-10T08:00", validUntil: "2026-10-20T08:00" };

const promotion: PromotionForm = {
  target: "FOOD",
  kind: "PERCENTAGE",
  value: "12.5",
  maxDiscount: "",
  minimumOrder: "5000",
  name: "  Lunch  ",
  description: "",
  audience: "EVERYONE",
  campaignId: "",
  perCustomerLimit: "1",
  totalUsageLimit: "",
  totalBudget: "",
  ...window,
};

describe("discount values", () => {
  it("stores a percentage in basis points and a fixed amount as written", () => {
    expect(valueFromInput("PERCENTAGE", "12,5")).toBe(1250);
    expect(valueFromInput("FIXED", "1000")).toBe(1000);
    expect(valueToInput("PERCENTAGE", 1250)).toBe("12.5");
    expect(valueToInput("FIXED", 1000)).toBe("1000");
  });
});

describe("promotion form", () => {
  it("builds the request the backend expects", () => {
    const body = promotionBody(promotion);

    expect(body).toMatchObject({
      name: "Lunch",
      target: "FOOD",
      kind: "PERCENTAGE",
      value: 1250,
      maxDiscount: null,
      minimumOrder: 5000,
      perCustomerLimit: 1,
      campaignId: null,
      description: null,
    });
    expect(body.validFrom).toBe(new Date("2026-10-10T08:00").toISOString());
  });

  it("explains what is missing", () => {
    expect(promotionProblem({ ...promotion, name: " " })).toBe("Give the promotion a name.");
    expect(promotionProblem({ ...promotion, value: "" })).toBe("Enter the size of the discount.");
    expect(promotionProblem({ ...promotion, value: "101" })).toBe("A percentage cannot be more than 100.");
    expect(promotionProblem({ ...promotion, validUntil: promotion.validFrom })).toBe("The offer must end after it starts.");
    expect(promotionProblem(promotion)).toBeNull();
  });
});

describe("coupon form", () => {
  const coupon: CouponForm = {
    target: "FOOD",
    kind: "FIXED",
    value: "1000",
    maxDiscount: "",
    minimumOrder: "",
    code: " welcome10 ",
    description: "",
    campaignId: "",
    usageLimitTotal: "100",
    usageLimitPerCustomer: "",
    listed: true,
    ...window,
  };

  it("writes the code in capitals", () => {
    expect(couponBody(coupon)).toMatchObject({ code: "WELCOME10", value: 1000, usageLimitTotal: 100, usageLimitPerCustomer: null });
  });

  it("refuses a code with spaces or a bad length", () => {
    expect(couponProblem({ ...coupon, code: "ab" })).toMatch(/4 to 20/);
    expect(couponProblem({ ...coupon, code: "has space" })).toMatch(/4 to 20/);
    expect(couponProblem(coupon)).toBeNull();
  });
});

describe("campaign form", () => {
  it("needs a name and an end after the start", () => {
    expect(campaignProblem({ name: "", objective: "", budget: "", headline: "", feastId: "", coupon: { amount: "", minimumOrder: "" }, ...window })).toBe("Give the campaign a name.");
    expect(campaignProblem({ name: "Weekend", objective: "", budget: "", headline: "", feastId: "", coupon: { amount: "", minimumOrder: "" }, validFrom: window.validUntil, validUntil: window.validFrom })).toBe(
      "The campaign must end after it starts.",
    );
    expect(campaignProblem({ name: "Weekend", objective: "", budget: "", headline: "", feastId: "", coupon: { amount: "", minimumOrder: "" }, ...window })).toBeNull();
    expect(campaignProblem({ name: "Weekend", objective: "", budget: "", headline: "Bonne année", feastId: "", coupon: { amount: "", minimumOrder: "" }, ...window })).toBe(
      "Choose the event whose restaurants the banner shows.",
    );
  });
});

describe("event form", () => {
  it("needs both days or neither, in order", () => {
    expect(feastProblem({ name: " ", startsOn: "", endsOn: "" })).toBe("Give the event a name.");
    expect(feastProblem({ name: "Tabaski", startsOn: "2027-05-16", endsOn: "" })).toBe("Enter the first and the last day, or neither.");
    expect(feastProblem({ name: "Tabaski", startsOn: "2027-05-16", endsOn: "2027-05-15" })).toBe("The last day cannot be before the first.");
    expect(feastProblem({ name: "Tabaski", startsOn: "", endsOn: "" })).toBeNull();
    expect(feastBody({ name: " Tabaski ", startsOn: "", endsOn: "" })).toEqual({ name: "Tabaski", startsOn: null, endsOn: null });
  });
});
