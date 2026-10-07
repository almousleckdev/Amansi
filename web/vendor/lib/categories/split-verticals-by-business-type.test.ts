import { describe, expect, it } from "vitest";
import type { CategoryTreeNode } from "./category-tree-node";
import { splitVerticalsByBusinessType } from "./split-verticals-by-business-type";

function vertical(id: string, businessTypes: string[]): CategoryTreeNode {
  return { id, name: id, slug: id, description: null, iconUrl: null, imageUrl: null, businessTypes, children: [] };
}

const VERTICALS = [vertical("food", ["RESTAURANT"]), vertical("coffee", ["COFFEE_SHOP"]), vertical("groceries", [])];

describe("splitVerticalsByBusinessType", () => {
  it("puts the categories recommended for the business type first and keeps the rest", () => {
    const { recommended, others } = splitVerticalsByBusinessType(VERTICALS, "COFFEE_SHOP");

    expect(recommended.map((item) => item.id)).toEqual(["coffee"]);
    expect(others.map((item) => item.id)).toEqual(["food", "groceries"]);
  });

  it("recommends nothing until a business type is chosen or when none matches", () => {
    expect(splitVerticalsByBusinessType(VERTICALS, undefined).recommended).toEqual([]);
    expect(splitVerticalsByBusinessType(VERTICALS, "OTHER").recommended).toEqual([]);
    expect(splitVerticalsByBusinessType(VERTICALS, "OTHER").others).toHaveLength(3);
  });
});
