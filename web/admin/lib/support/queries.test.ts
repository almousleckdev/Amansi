import { describe, expect, it } from "vitest";
import { supportPath } from "./queries";

describe("supportPath", () => {
  it("adds the status only when one is chosen", () => {
    expect(supportPath("ALL", 0)).toBe("/api/driver-support-requests?page=0&size=20");
    expect(supportPath("OPEN", 2)).toBe("/api/driver-support-requests?page=2&size=20&status=OPEN");
  });
});
