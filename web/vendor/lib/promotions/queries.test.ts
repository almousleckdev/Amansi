import { describe, expect, it } from "vitest";
import { campaignsPath, offersPath } from "./queries";

describe("offersPath", () => {
  it("sends only the filters that are on", () => {
    expect(offersPath("promotions", { status: "ALL", search: "", page: 0 })).toBe("/api/promotions?page=0&size=20");
    expect(offersPath("coupons", { status: "PAUSED", search: " lunch ", page: 1 })).toBe("/api/coupons?page=1&size=20&status=PAUSED&search=lunch");
  });
});

describe("campaignsPath", () => {
  it("sends the status", () => {
    expect(campaignsPath({ status: "ACTIVE", search: "", page: 0 })).toBe("/api/campaigns?page=0&size=20&status=ACTIVE");
  });
});
