import { describe, expect, it } from "vitest";
import { flattenCategoryTree } from "./flatten-category-tree";
import type { CategoryTreeNode } from "./category-tree-node";

function node(id: string, children: CategoryTreeNode[] = []): CategoryTreeNode {
  return { id, name: id.toUpperCase(), slug: id, description: null, iconUrl: null, imageUrl: null, businessTypes: [], children };
}

describe("flattenCategoryTree", () => {
  it("lists every category parent first with its path and depth", () => {
    const choices = flattenCategoryTree([node("food", [node("pizza", [node("thin")])]), node("coffee")]);

    expect(choices.map((choice) => choice.path)).toEqual(["FOOD", "FOOD › PIZZA", "FOOD › PIZZA › THIN", "COFFEE"]);
    expect(choices.map((choice) => choice.depth)).toEqual([0, 1, 2, 0]);
  });

  it("returns nothing for an empty taxonomy", () => {
    expect(flattenCategoryTree([])).toEqual([]);
  });
});
