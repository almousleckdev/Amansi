import { describe, expect, it } from "vitest";
import { sameSelection } from "./same-selection";

describe("sameSelection", () => {
  it("ignores order", () => {
    expect(sameSelection(["A", "B"], ["B", "A"])).toBe(true);
  });

  it("detects added, removed and swapped items", () => {
    expect(sameSelection(["A"], ["A", "B"])).toBe(false);
    expect(sameSelection(["A", "B"], ["A"])).toBe(false);
    expect(sameSelection(["A", "B"], ["A", "C"])).toBe(false);
  });
});
