import { describe, expect, it } from "vitest";
import { interpolatePosition } from "./interpolate-position";

const from = { lat: 12.6, lng: -8.0 };
const to = { lat: 12.7, lng: -8.2 };

describe("interpolatePosition", () => {
  it("starts where it was", () => {
    expect(interpolatePosition(from, to, 0)).toEqual(from);
  });

  it("ends where it is going", () => {
    expect(interpolatePosition(from, to, 1)).toEqual(to);
  });

  it("is halfway at half the time", () => {
    const half = interpolatePosition(from, to, 0.5);

    expect(half.lat).toBeCloseTo(12.65, 10);
    expect(half.lng).toBeCloseTo(-8.1, 10);
  });

  it("never goes past either end", () => {
    expect(interpolatePosition(from, to, -3)).toEqual(from);
    expect(interpolatePosition(from, to, 7)).toEqual(to);
  });
});
