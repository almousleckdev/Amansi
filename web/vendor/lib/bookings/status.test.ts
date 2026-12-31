import { describe, expect, it } from "vitest";
import { buildBooking } from "@/components/bookings/booking-fixtures";
import {
  BOOKING_STATUS_LABELS,
  actionRequiresReason,
  availableActions,
  bookingStatusVariant,
  formatBookingTime,
  mayChangeTables,
} from "./status";

const BEFORE = new Date("2026-10-10T12:00:00Z");
const AFTER = new Date("2026-10-10T19:30:00Z");

describe("booking status", () => {
  it("lets the restaurant accept or decline a pending request", () => {
    expect(availableActions(buildBooking({ status: "PENDING" }), BEFORE)).toEqual(["accept", "decline"]);
  });

  it("lets the restaurant cancel an accepted booking only", () => {
    expect(availableActions(buildBooking({ status: "ACCEPTED" }), BEFORE)).toEqual(["cancel"]);
    expect(availableActions(buildBooking({ status: "DECLINED" }), BEFORE)).toEqual([]);
    expect(availableActions(buildBooking({ status: "CANCELLED" }), BEFORE)).toEqual([]);
  });

  it("offers no answer once the booking started or the customer was recorded", () => {
    expect(availableActions(buildBooking({ status: "PENDING" }), AFTER)).toEqual([]);
    expect(availableActions(buildBooking({ status: "ACCEPTED" }), AFTER)).toEqual([]);
    expect(availableActions(buildBooking({ status: "ACCEPTED", attendance: "ARRIVED" }), BEFORE)).toEqual([]);
  });

  it("lets the tables change until the customer left, did not come, or the day is over", () => {
    const seated = { status: "ACCEPTED", attendance: "ARRIVED", attendanceActions: ["LEFT", "CLEAR"] } as const;
    const change = (overrides: Parameters<typeof buildBooking>[0], now = AFTER) => mayChangeTables(buildBooking(overrides), now);

    expect(change({ status: "PENDING" }, BEFORE)).toBe(true);
    expect(change({ ...seated, attendanceActions: [...seated.attendanceActions] })).toBe(true);
    expect(change({ status: "PENDING" })).toBe(false);
    expect(change({ status: "ACCEPTED", attendance: "NO_SHOW", attendanceActions: ["CLEAR"] })).toBe(false);
    expect(change({ status: "ACCEPTED", attendance: "ARRIVED", leftAt: "2026-10-10T19:20:00Z", attendanceActions: ["CLEAR"] })).toBe(false);
    expect(change({ status: "ACCEPTED" })).toBe(false);
    expect(change({ status: "DECLINED" }, BEFORE)).toBe(false);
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
