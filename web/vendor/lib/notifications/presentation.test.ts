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

  it("sends a table request that still waits to the bookings", () => {
    expect(describeNotification({ type: "BOOKING_STILL_WAITING", params: {} })).toMatchObject({
      title: "A table request is waiting",
      href: "/bookings",
    });
  });

  it.each([
    ["BOOKING_CONFIRMED_BY_CUSTOMER", "They are coming: 4 guests at Hamdallaye, 31 Dec, 20:00."],
    ["BOOKING_DAY_SUMMARY", "2 bookings at Hamdallaye, the first at 31 Dec, 20:00."],
    ["BOOKING_IN_ONE_HOUR", "4 guests at Hamdallaye, 31 Dec, 20:00."],
    ["BOOKING_ATTENDANCE_DUE", "4 guests at Hamdallaye, 31 Dec, 20:00."],
  ] as const)("explains %s and leads to the bookings", (type, body) => {
    const params = { locationName: "Hamdallaye", startsAt: "2026-12-31T20:00:00Z", partySize: "4", bookings: "2" };

    expect(describeNotification({ type, params })).toMatchObject({ body, href: "/bookings" });
  });

  it.each([
    ["PARTY_REQUESTED", "New party request"],
    ["PARTY_STILL_WAITING", "A party request is waiting"],
    ["PARTY_ACCEPTED", "Party confirmed"],
    ["PARTY_CANCELLED", "Party cancelled"],
  ])("tells about a party: %s", (type, title) => {
    const params = { locationName: "ACI 2000", startsAt: "2027-01-09T19:00:00Z", partySize: "40", partyId: "p" };
    const text = describeNotification({ type, params });
    expect(text.title).toBe(title);
    expect(text.body).toContain("40 guests at ACI 2000");
    expect(text.href).toBe("/bookings");
  });

  it("points an unpaid subscription to the subscription page", () => {
    expect(describeNotification({ type: "SUBSCRIPTION_LAPSED", params: {} }).href).toBe("/finance/subscription");
  });

  it.each([
    ["ORDER_RIDER_ASSIGNED", "A rider is coming to collect order AMS-1.", "/orders/active"],
    ["ORDER_RIDER_AT_RESTAURANT", "A rider is waiting for order AMS-1.", "/orders/active"],
    ["ORDER_HANDED_TO_RIDER", "The rider collected order AMS-1.", "/orders/history"],
    ["ORDER_REACHED_CUSTOMER", "Order AMS-1 was delivered to the customer.", "/orders/history"],
    ["ORDER_UNANSWERED", "Order AMS-1 got no answer in time and was cancelled.", "/orders/history"],
  ])("follows an order: %s", (type, body, href) => {
    expect(describeNotification({ type, params: { orderReference: "AMS-1", orderId: "1" } })).toMatchObject({ body, href });
  });

  it.each([
    ["NEW_TABLE_ORDER", "New order at table 6", "Answer order AMS-1 in the Naddina restaurant app."],
    ["TABLE_ORDER_CANCELLED_BY_CUSTOMER", "Order cancelled at table 6", "The customer cancelled order AMS-1."],
    ["TABLE_ORDER_UNANSWERED", "Order closed at table 6", "Order AMS-1 got no answer in time and was cancelled."],
    ["TABLE_CASH_ASKED", "Table 6 wants to pay in cash", "Collect the cash at the table."],
    ["TABLE_BILL_PAID", "Table 6 has paid", "The customer paid in the app."],
    ["TABLE_JOIN_ASKED", "Someone wants to join table 6", "Accept or decline in the Naddina restaurant app."],
    ["TABLE_WAITER_CALLED", "Table 6 is calling the waiter", "Water or cutlery."],
  ])("names the table of a table order: %s", (type, title, body) => {
    expect(describeNotification({ type, params: { orderReference: "AMS-1", tableNumber: "6", reason: "WATER_OR_CUTLERY" } })).toMatchObject({ title, body });
  });

  it("says until when an overdue subscription can be paid", () => {
    expect(describeNotification({ type: "SUBSCRIPTION_OVERDUE", params: { suspendedAt: "2026-10-10T18:00:00Z" } })).toMatchObject({
      body: "Pay before 10 Oct, 18:00 to avoid being suspended.",
      href: "/finance/subscription",
    });
  });

  it("names the offer that was declined and why", () => {
    expect(describeNotification({ type: "OFFER_REJECTED", params: { kind: "COUPON", offerName: "Half price", reason: "Too generous" } })).toMatchObject({
      body: '"Half price" was declined: Too generous',
      href: "/promotions/coupons",
    });
  });

  it("gives the reason Naddina paused an offer", () => {
    expect(describeNotification({ type: "OFFER_PAUSED", params: { kind: "PROMOTION", offerName: "Lunch", reason: "Misleading price" } }).body).toBe(
      'Naddina paused "Lunch": Misleading price',
    );
  });

  it("gives the reason of a suspension", () => {
    expect(describeNotification({ type: "BUSINESS_SUSPENDED", params: { reason: "Complaints" } }).body).toBe("Complaints");
  });

  it("falls back to a plain notification for a type it does not know", () => {
    expect(describeNotification({ type: "SOMETHING_NEW", params: {} })).toEqual({ title: "Notification", body: null, href: "/dashboard" });
  });
});
