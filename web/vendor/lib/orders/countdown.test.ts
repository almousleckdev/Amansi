import { describe, expect, it } from "vitest";
import { formatCountdown, remainingMs } from "./countdown";

describe("countdown", () => {
  const respondBy = "2026-09-26T12:15:00Z";

  it("computes the remaining time and never goes negative", () => {
    expect(remainingMs(respondBy, new Date("2026-09-26T12:02:20Z").getTime())).toBe(12 * 60_000 + 40_000);
    expect(remainingMs(respondBy, new Date("2026-09-26T12:15:00Z").getTime())).toBe(0);
    expect(remainingMs(respondBy, new Date("2026-09-26T12:20:00Z").getTime())).toBe(0);
  });

  it("formats minutes and seconds", () => {
    expect(formatCountdown(12 * 60_000 + 40_000)).toBe("12:40");
    expect(formatCountdown(5_000)).toBe("0:05");
    expect(formatCountdown(0)).toBe("0:00");
    expect(formatCountdown(61_000)).toBe("1:01");
  });
});
