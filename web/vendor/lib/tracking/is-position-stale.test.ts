import { describe, expect, it } from "vitest";
import { isPositionStale } from "./is-position-stale";

describe("isPositionStale", () => {
  it("is not stale before any live position arrived", () => {
    expect(isPositionStale(null, 1_000_000)).toBe(false);
  });

  it("is fresh up to 20 seconds after the last position", () => {
    expect(isPositionStale(1_000, 1_000)).toBe(false);
    expect(isPositionStale(1_000, 21_000)).toBe(false);
  });

  it("is stale once more than 20 seconds went by", () => {
    expect(isPositionStale(1_000, 21_001)).toBe(true);
  });
});
