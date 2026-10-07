import { describe, expect, it } from "vitest";
import { buildBookingsPath } from "./queries";

describe("buildBookingsPath", () => {
  it("asks for the view and the page", () => {
    expect(buildBookingsPath({ view: "UPCOMING", page: 2, size: 20 })).toBe("/api/bookings?view=UPCOMING&page=2&size=20");
  });
});
