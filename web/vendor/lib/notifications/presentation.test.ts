import { describe, expect, it } from "vitest";
import { describeNotification } from "./presentation";

describe("describeNotification", () => {
  it("sends a new order to the active orders", () => {
    expect(describeNotification({ type: "NEW_ORDER", params: { orderReference: "AMS-1" } })).toMatchObject({
      title: "New order",
      href: "/orders/active",
    });
  });

  it("says how many guests asked for a table", () => {
    const one = describeNotification({ type: "NEW_BOOKING_REQUEST", params: { partySize: "1", locationName: "Hamdallaye", startsAt: "2026-10-10T18:00:00Z" } });
    const four = describeNotification({ type: "NEW_BOOKING_REQUEST", params: { partySize: "4", locationName: "Hamdallaye", startsAt: "2026-10-10T18:00:00Z" } });

    expect(one.body).toContain("1 guest at Hamdallaye");
    expect(four.body).toContain("4 guests at Hamdallaye");
  });

  it("points an unpaid subscription to the subscription page", () => {
    expect(describeNotification({ type: "SUBSCRIPTION_LAPSED", params: {} }).href).toBe("/finance/subscription");
  });

  it("falls back to a plain notification for a type it does not know", () => {
    expect(describeNotification({ type: "SOMETHING_NEW", params: {} })).toEqual({ title: "Notification", body: null, href: "/dashboard" });
  });
});
