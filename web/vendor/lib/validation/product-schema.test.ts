import { describe, expect, it } from "vitest";
import { optionGroupSchema } from "./product-schema";

const BASE = {
  name: "Extras",
  choice: "MANY" as const,
  required: false,
  minChoices: "0",
  maxChoices: "2",
  options: [
    { name: "Cheese", priceDelta: "300" },
    { name: "Egg", priceDelta: "0" },
  ],
};

function messages(values: unknown): string[] {
  const result = optionGroupSchema.safeParse(values);
  return result.success ? [] : result.error.issues.map((issue) => issue.message);
}

describe("optionGroupSchema", () => {
  it("accepts an optional group of several choices", () => {
    expect(messages(BASE)).toEqual([]);
  });

  it("accepts a single-choice group without looking at the several-choice limits", () => {
    expect(messages({ ...BASE, choice: "ONE", minChoices: "x", maxChoices: "x" }).filter((m) => m.includes("whole"))).not.toEqual([]);
    expect(messages({ ...BASE, choice: "ONE", minChoices: "0", maxChoices: "1" })).toEqual([]);
  });

  it("needs a group name and at least one named option", () => {
    expect(messages({ ...BASE, name: " " })).toContain("Group name is required");
    expect(messages({ ...BASE, options: [] })).toContain("Add at least one option");
    expect(messages({ ...BASE, options: [{ name: "", priceDelta: "0" }] })).toContain("Option name is required");
  });

  it("extra prices are whole FCFA amounts", () => {
    expect(messages({ ...BASE, options: [{ name: "Cheese", priceDelta: "1.5" }] })).toContain("Enter a whole amount in FCFA");
  });

  it("several choices means at least two", () => {
    expect(messages({ ...BASE, maxChoices: "1" }).join(" ")).toContain("at least 2");
  });

  it("cannot allow more choices than there are options", () => {
    expect(messages({ ...BASE, maxChoices: "3" })).toContain("More choices than options added");
  });

  it("a required group cannot ask for more at least than at most", () => {
    expect(messages({ ...BASE, required: true, minChoices: "3", maxChoices: "2" }).join(" ")).toContain("At least");
  });
});
