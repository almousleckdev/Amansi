import { describe, expect, it } from "vitest";
import { filterSuggestions, suggestionKinds } from "./filter";
import type { CategorySuggestion } from "./category-suggestion";

const SUGGESTIONS = [
  { id: "1", kind: "BUSINESS", suggestedName: "Senegalese", businessId: "b", status: "PENDING", createdAt: "x" },
  { id: "2", kind: "PRODUCT", suggestedName: "Wraps", businessId: "b", status: "PENDING", createdAt: "x" },
] as CategorySuggestion[];

describe("filterSuggestions", () => {
  it("filters by kind and name", () => {
    expect(filterSuggestions(SUGGESTIONS, { kind: "PRODUCT", search: "" }).map((item) => item.id)).toEqual(["2"]);
    expect(filterSuggestions(SUGGESTIONS, { kind: "ALL", search: "sene" }).map((item) => item.id)).toEqual(["1"]);
  });

  it("lists the kinds that have a suggestion", () => {
    expect(suggestionKinds(SUGGESTIONS)).toEqual(["BUSINESS", "PRODUCT"]);
  });
});
