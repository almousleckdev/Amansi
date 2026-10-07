import { describe, expect, it } from "vitest";
import { campaignsPath, offersPath } from "./queries";

describe("offersPath", () => {
  it("sends only the filters that are on", () => {
    expect(offersPath("promotions", { status: "ALL", owner: "ALL", funding: "ALL", search: "", page: 0 })).toBe("/api/promotions?page=0&size=20");
    expect(offersPath("coupons", { status: "PENDING_APPROVAL", owner: "VENDOR", funding: "ALL", search: " awa ", page: 2 })).toBe(
      "/api/coupons?page=2&size=20&status=PENDING_APPROVAL&owner=VENDOR&search=awa",
    );
  });
});

describe("campaignsPath", () => {
  it("sends the status and owner", () => {
    expect(campaignsPath({ status: "PAUSED", owner: "PLATFORM", search: "", page: 0 })).toBe("/api/campaigns?page=0&size=20&status=PAUSED&owner=PLATFORM");
  });
});
