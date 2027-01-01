import { describe, expect, it } from "vitest";
import { isTableCode } from "./is-table-code";

describe("isTableCode", () => {
  it("accepts the code printed on a table card", () => {
    expect(isTableCode("a1b2c3d4e5f6a1b2c3d4e5f6")).toBe(true);
  });

  it.each(["", "a b", "a/b", "../x", "<script>", "a".repeat(65)])("refuses %j", (value) => {
    expect(isTableCode(value)).toBe(false);
  });
});
