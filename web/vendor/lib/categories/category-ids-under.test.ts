import { describe, expect, it } from "vitest";
import { categoryIdsUnder } from "./category-ids-under";
import type { CategoryTreeNode } from "./category-tree-node";

function node(id: string, children: CategoryTreeNode[] = []): CategoryTreeNode {
  return { id, name: id, slug: id, description: null, iconUrl: null, imageUrl: null, businessTypes: [], children };
}

describe("categoryIdsUnder", () => {
  it("lists every descendant but not the category itself", () => {
    expect(categoryIdsUnder(node("food", [node("pizza", [node("thin")]), node("burgers")]))).toEqual(["pizza", "thin", "burgers"]);
  });

  it("is empty for a category without subcategories", () => {
    expect(categoryIdsUnder(node("convenience"))).toEqual([]);
  });
});
