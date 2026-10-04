import { describe, expect, it } from "vitest";
import { choiceKindOf, describeRequirement, describeRule, selectionLimits } from "./option-rules";

describe("choiceKindOf", () => {
  it("is one choice when at most one option can be picked", () => {
    expect(choiceKindOf({ maxSelections: 1 })).toBe("ONE");
    expect(choiceKindOf({ maxSelections: 0 })).toBe("ONE");
  });

  it("is several choices when more than one option can be picked", () => {
    expect(choiceKindOf({ maxSelections: 3 })).toBe("MANY");
  });
});

describe("selectionLimits", () => {
  it("a required single choice means exactly one", () => {
    expect(selectionLimits("ONE", true, 5, 5)).toEqual({ min: 1, max: 1 });
  });

  it("an optional single choice means none or one", () => {
    expect(selectionLimits("ONE", false, 5, 5)).toEqual({ min: 0, max: 1 });
  });

  it("an optional group of several allows none up to the maximum", () => {
    expect(selectionLimits("MANY", false, 2, 4)).toEqual({ min: 0, max: 4 });
  });

  it("a required group of several needs at least one", () => {
    expect(selectionLimits("MANY", true, 0, 4)).toEqual({ min: 1, max: 4 });
    expect(selectionLimits("MANY", true, 2, 4)).toEqual({ min: 2, max: 4 });
  });
});

describe("describeRule", () => {
  it("reads as plain words", () => {
    expect(describeRule({ required: true, minSelections: 1, maxSelections: 1 })).toBe("Choose 1");
    expect(describeRule({ required: false, minSelections: 0, maxSelections: 1 })).toBe("Choose 1");
    expect(describeRule({ required: false, minSelections: 0, maxSelections: 3 })).toBe("Choose up to 3");
    expect(describeRule({ required: true, minSelections: 2, maxSelections: 4 })).toBe("Choose 2 to 4");
    expect(describeRule({ required: true, minSelections: 3, maxSelections: 3 })).toBe("Choose 3");
  });
});

describe("describeRequirement", () => {
  it("says required or optional", () => {
    expect(describeRequirement({ required: true })).toBe("Required");
    expect(describeRequirement({ required: false })).toBe("Optional");
  });
});
