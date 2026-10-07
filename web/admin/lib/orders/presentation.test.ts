import { describe, expect, it } from "vitest";
import {
  CANCEL_REASON_LABELS,
  ORDER_STATUS_FILTERS,
  ORDER_STATUS_LABELS,
  formatDeliveryAddress,
  formatDistance,
  formatMoney,
  orderStatusVariant,
} from "./presentation";
import type { OrderStatus } from "./order-status";

describe("order presentation", () => {
  it("labels every status the backend can send", () => {
    const statuses: OrderStatus[] = [
      "PENDING_PAYMENT",
      "PLACED",
      "ACCEPTED",
      "PREPARING",
      "READY_FOR_PICKUP",
      "REJECTED",
      "CANCELLED",
    ];

    for (const status of statuses) {
      expect(ORDER_STATUS_LABELS[status]).toBeTruthy();
      expect(ORDER_STATUS_FILTERS.some((filter) => filter.value === status)).toBe(true);
    }
  });

  it("explains every reason an order can be cancelled for", () => {
    expect(Object.keys(CANCEL_REASON_LABELS).sort()).toEqual(
      ["CUSTOMER_REQUEST", "PAYMENT_EXPIRED", "VENDOR_CANCELLED", "VENDOR_NO_RESPONSE"].sort(),
    );
  });

  it("shows closed orders as destructive and new ones as the default", () => {
    expect(orderStatusVariant("CANCELLED")).toBe("destructive");
    expect(orderStatusVariant("REJECTED")).toBe("destructive");
    expect(orderStatusVariant("PLACED")).toBe("default");
    expect(orderStatusVariant("READY_FOR_PICKUP")).toBe("outline");
  });

  it("formats whole francs with a space as the thousands separator", () => {
    expect(formatMoney({ amountMinorUnits: 9425, currency: "XOF" }).replace(/\s/g, " ")).toBe("9 425 FCFA");
    expect(formatMoney({ amountMinorUnits: 0, currency: "XOF" })).toBe("0 FCFA");
  });

  it("keeps an unknown currency code as its label", () => {
    expect(formatMoney({ amountMinorUnits: 5, currency: "EUR" })).toBe("5 EUR");
  });

  it("joins the known address parts and skips the empty ones", () => {
    expect(
      formatDeliveryAddress({ landmark: "blue gate", buildingDetails: " ", street: "Rue 12", neighborhood: null, city: "Bamako" }),
    ).toBe("blue gate, Rue 12, Bamako");
  });

  it("shows short distances in metres and longer ones in kilometres", () => {
    expect(formatDistance(850)).toBe("850 m");
    expect(formatDistance(3200)).toBe("3.2 km");
  });
});
