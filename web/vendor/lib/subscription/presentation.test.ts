import { describe, expect, it } from "vitest";
import { daysUntil, subscriptionNotice } from "./presentation";
import type { Subscription } from "./subscription";

const NOW = Date.parse("2026-09-26T12:00:00Z");

function subscription(overrides: Partial<Subscription>): Subscription {
  return {
    businessId: "b",
    businessName: "Chez Awa",
    businessStatus: "ACTIVE",
    monthlyFee: 10000,
    currency: "XOF",
    dueAt: "2026-10-26T12:00:00Z",
    graceEndsAt: "2026-10-29T12:00:00Z",
    status: "CURRENT",
    suspendedForNonPayment: false,
    lastPaymentAt: null,
    ...overrides,
  };
}

describe("subscriptionNotice", () => {
  it("stays quiet while the payment is far away", () => {
    expect(subscriptionNotice(subscription({}), NOW)).toBeNull();
  });

  it("reminds the restaurant in the last week", () => {
    const notice = subscriptionNotice(subscription({ dueAt: "2026-09-30T12:00:00Z" }), NOW);

    expect(notice?.tone).toBe("reminder");
    expect(notice?.title).toBe("Your subscription payment is due in 4 days");
    expect(notice?.message).toContain("10 000 FCFA");
  });

  it("warns during the grace period and names the day the restaurant is suspended", () => {
    const notice = subscriptionNotice(
      subscription({ status: "GRACE", dueAt: "2026-09-25T12:00:00Z", graceEndsAt: "2026-09-28T12:00:00Z" }),
      NOW,
    );

    expect(notice?.tone).toBe("warning");
    expect(notice?.message).toContain("28 September 2026");
  });

  it("tells a lapsed restaurant it is hidden and how it comes back", () => {
    const notice = subscriptionNotice(subscription({ status: "LAPSED" }), NOW);

    expect(notice?.tone).toBe("suspended");
    expect(notice?.message).toContain("reactivated as soon as the payment is recorded");
  });
});

describe("daysUntil", () => {
  it("rounds a partial day up", () => {
    expect(daysUntil("2026-09-27T00:00:00Z", NOW)).toBe(1);
  });
});
