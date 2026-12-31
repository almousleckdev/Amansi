import { describe, expect, it } from "vitest";
import { attendanceLabel } from "./attendance-labels";

describe("attendanceLabel", () => {
  it("says that the customer confirmed until they arrive", () => {
    expect(attendanceLabel({ attendance: null, leftAt: null, confirmedByCustomer: false })).toBe("Expected");
    expect(attendanceLabel({ attendance: null, leftAt: null, confirmedByCustomer: true })).toBe("Confirmed");
    expect(attendanceLabel({ attendance: "ARRIVED", leftAt: null, confirmedByCustomer: true })).toBe("Here");
  });
});
