import { describe, expect, it } from "vitest";
import {
  BOOKING_STATUS_LABELS,
  actionRequiresReason,
  availableActions,
  bookingStatusVariant,
  formatBookingTime,
} from "./status";

describe("booking status", () => {
  it("lets the restaurant accept or decline a pending request", () => {
    expect(availableActions("PENDING")).toEqual(["accept", "decline"]);
  });

  it("lets the restaurant cancel an accepted booking only", () => {
    expect(availableActions("ACCEPTED")).toEqual(["cancel"]);
    expect(availableActions("DECLINED")).toEqual([]);
    expect(availableActions("CANCELLED")).toEqual([]);
  });

  it("asks for a reason when declining or cancelling but not when accepting", () => {
    expect(actionRequiresReason("decline")).toBe(true);
    expect(actionRequiresReason("cancel")).toBe(true);
    expect(actionRequiresReason("accept")).toBe(false);
  });

  it("labels every status", () => {
    expect(Object.keys(BOOKING_STATUS_LABELS).sort()).toEqual(["ACCEPTED", "CANCELLED", "DECLINED", "PENDING"]);
  });

  it("highlights requests that still need an answer and flags the ended ones", () => {
    expect(bookingStatusVariant("PENDING")).toBe("default");
    expect(bookingStatusVariant("ACCEPTED")).toBe("secondary");
    expect(bookingStatusVariant("DECLINED")).toBe("destructive");
    expect(bookingStatusVariant("CANCELLED")).toBe("destructive");
  });

  it("formats the booking time in the restaurant's time zone", () => {
    expect(formatBookingTime("2026-10-10T19:00:00Z")).toBe("Sat 10 Oct, 19:00");
  });
});
