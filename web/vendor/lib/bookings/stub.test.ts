import { describe, expect, it } from "vitest";
import { bookingStub } from "@/lib/bookings/stub";

describe("bookingStub", () => {
  it("splits a booking time into the parts shown on the date stub", () => {
    expect(bookingStub("2026-10-09T19:30:00Z")).toEqual({ weekday: "Fri", day: "9", month: "Oct", time: "19:30" });
  });
});
