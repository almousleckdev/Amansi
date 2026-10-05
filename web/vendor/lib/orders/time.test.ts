import { describe, expect, it } from "vitest";
import { formatTimeAgo, isUrgent } from "./time";

const NOW = new Date("2026-09-26T12:00:00Z").getTime();

describe("formatTimeAgo", () => {
  it("says just now under a minute", () => {
    expect(formatTimeAgo("2026-09-26T11:59:30Z", NOW)).toBe("Just now");
  });

  it("counts minutes under an hour", () => {
    expect(formatTimeAgo("2026-09-26T11:48:00Z", NOW)).toBe("12 min ago");
  });

  it("counts hours under a day", () => {
    expect(formatTimeAgo("2026-09-26T08:30:00Z", NOW)).toBe("3 h ago");
  });

  it("says yesterday for the day before", () => {
    expect(formatTimeAgo("2026-09-25T10:00:00Z", NOW)).toBe("Yesterday");
  });

  it("shows the date after two days", () => {
    expect(formatTimeAgo("2026-09-20T10:00:00Z", NOW)).toBe("20 Sept");
  });

  it("never shows a time in the future", () => {
    expect(formatTimeAgo("2026-09-26T12:05:00Z", NOW)).toBe("Just now");
  });
});

describe("isUrgent", () => {
  it("is urgent in the last three minutes only", () => {
    expect(isUrgent(2 * 60_000)).toBe(true);
    expect(isUrgent(4 * 60_000)).toBe(false);
  });

  it("is not urgent when the time is over", () => {
    expect(isUrgent(0)).toBe(false);
  });
});
