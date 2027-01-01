import { describe, expect, it } from "vitest";
import { campaignProblem, couponBody, couponProblem, promotionBody, promotionProblem, valueFromInput, valueToInput } from "./form";
import { availableKinds } from "./available-kinds";
import { withDishes } from "./with-dishes";
import { withFeast } from "./with-feast";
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
  occasion: "OTHER",
  feastId: null,
  scope: "BUSINESS",
  locationIds: [],
  selection: "MENU",
  itemIds: [],
  activeDays: [],
  activeFrom: "",
  activeUntil: "",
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
    expect(promotionProblem({ ...promotion, value: "71" })).toBe("A percentage cannot be more than 70.");
    expect(promotionProblem({ ...promotion, validUntil: promotion.validFrom })).toBe("The offer must end after it starts.");
    expect(promotionProblem({ ...promotion, scope: "LOCATIONS", locationIds: [] })).toBe("Choose at least one location.");
    expect(promotionProblem(promotion)).toBeNull();
  });
});

describe("a promotion on chosen dishes", () => {
  const dishes: PromotionForm = { ...promotion, selection: "DISHES", itemIds: ["d1", "d2"] };

  it("sends the dishes, the days and the hours", () => {
    expect(promotionBody({ ...dishes, activeDays: ["MONDAY"], activeFrom: "15:00", activeUntil: "17:00" })).toMatchObject({
      selection: "DISHES",
      itemIds: ["d1", "d2"],
      activeDays: ["MONDAY"],
      activeFrom: "15:00",
      activeUntil: "17:00",
    });
    expect(promotionBody(promotion)).toMatchObject({ selection: "MENU", itemIds: [], activeDays: null, activeFrom: null, activeUntil: null });
  });

  it("gives one free without asking an amount, and a set menu at its price", () => {
    const oneFree: PromotionForm = { ...dishes, kind: "ONE_FREE", value: "" };
    expect(promotionProblem(oneFree)).toBeNull();
    expect(promotionBody(oneFree)).toMatchObject({ kind: "ONE_FREE", value: 1 });
    expect(promotionBody({ ...dishes, kind: "SET_PRICE", value: "3000" })).toMatchObject({ kind: "SET_PRICE", value: 3000 });
  });

  it("explains what is missing", () => {
    expect(promotionProblem({ ...dishes, itemIds: [] })).toBe("Choose what is on offer.");
    expect(promotionProblem({ ...dishes, occasion: "FEAST" })).toBe("Choose the event.");
    expect(promotionProblem({ ...dishes, activeFrom: "15:00" })).toBe("Give both hours, or none.");
    expect(promotionProblem({ ...dishes, activeFrom: "15:00", activeUntil: "15:00" })).toBe("The two hours must be different.");
  });

  it("offers a free dish on chosen dishes and a set menu from two", () => {
    expect(availableKinds("MENU", [])).toEqual(["PERCENTAGE", "FIXED"]);
    expect(availableKinds("GROUPS", ["g1", "g2"])).toEqual(["PERCENTAGE", "FIXED", "ONE_FREE"]);
    expect(availableKinds("DISHES", ["d1"])).not.toContain("SET_PRICE");
    expect(availableKinds("DISHES", ["d1", "d2"])).toContain("SET_PRICE");
  });

  it("gives up a set menu when a dish leaves it", () => {
    const setMenu: PromotionForm = { ...dishes, kind: "SET_PRICE", value: "3000" };
    expect(withDishes(setMenu, "DISHES", ["d1"])).toMatchObject({ kind: "PERCENTAGE", value: "", itemIds: ["d1"] });
    expect(withDishes(setMenu, "DISHES", ["d1", "d2", "d3"])).toMatchObject({ kind: "SET_PRICE", value: "3000" });
  });

  it("takes the name and the dates of the event, never starting in the past", () => {
    const feast = { id: "f1", code: null, name: "Tabaski", startsOn: "2026-10-15", endsOn: "2026-10-17" };
    expect(withFeast({ ...promotion, name: "" }, feast)).toMatchObject({
      feastId: "f1",
      name: "Tabaski",
      validFrom: "2026-10-15T00:00",
      validUntil: "2026-10-17T23:59",
    });
    expect(withFeast(promotion, { ...feast, startsOn: "2026-10-01" }).validFrom).toBe(promotion.validFrom);
    expect(withFeast(promotion, { ...feast, startsOn: null, endsOn: null }).validUntil).toBe(promotion.validUntil);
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
    expect(campaignProblem({ name: "", objective: "", budget: "", ...window })).toBe("Give the campaign a name.");
    expect(campaignProblem({ name: "Weekend", objective: "", budget: "", validFrom: window.validUntil, validUntil: window.validFrom })).toBe(
      "The campaign must end after it starts.",
    );
    expect(campaignProblem({ name: "Weekend", objective: "", budget: "", ...window })).toBeNull();
  });
});
