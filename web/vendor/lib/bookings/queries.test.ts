import { describe, expect, it } from "vitest";
import { buildAgendaPath, buildBookingsPath } from "./queries";

describe("buildBookingsPath", () => {
  it("asks for the view and the page", () => {
    expect(buildBookingsPath({ view: "UPCOMING", page: 2, size: 20 })).toBe("/api/bookings?view=UPCOMING&page=2&size=20");
  });
});

describe("buildAgendaPath", () => {
  it("leaves the day out so the server answers with today", () => {
    expect(buildAgendaPath("loc-1", null)).toBe("/api/bookings/agenda?locationId=loc-1");
    expect(buildAgendaPath("loc-1", "2026-10-10")).toBe("/api/bookings/agenda?locationId=loc-1&date=2026-10-10");
  });
});
