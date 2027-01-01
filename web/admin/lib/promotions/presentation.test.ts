import { describe, expect, it } from "vitest";
import { describeDiscount } from "./presentation";

describe("describeDiscount", () => {
  it("names the offers only a restaurant can make", () => {
    expect(describeDiscount("ONE_FREE", 1, "FOOD")).toBe("One bought, one free");
    expect(describeDiscount("SET_PRICE", 3000, "FOOD")).toBe("Set menu at 3 000 FCFA");
  });

  it("names the plain discounts", () => {
    expect(describeDiscount("PERCENTAGE", 1000, "FOOD")).toBe("10 % off the food");
    expect(describeDiscount("PERCENTAGE", 10000, "DELIVERY_FEE")).toBe("Free delivery");
  });
});
