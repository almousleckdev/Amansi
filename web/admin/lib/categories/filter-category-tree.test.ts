import { describe, expect, it } from "vitest";
import { buildCategoryTree } from "./build-category-tree";
import { countNodes, filterCategoryTree } from "./filter-category-tree";
import type { ManagedCategory } from "./managed-category";

function category(id: string, parentId: string | null, name: string, status: "ACTIVE" | "DEPRECATED" = "ACTIVE"): ManagedCategory {
  return { id, parentId, name, slug: name.toLowerCase(), description: null, displayOrder: 1, status } as ManagedCategory;
}

const TREE = buildCategoryTree([
  category("food", null, "Food"),
  category("pizza", "food", "Pizza"),
  category("fast", "food", "Fast Food", "DEPRECATED"),
  category("coffee", null, "Coffee"),
]);

const ids = (nodes: ReturnType<typeof buildCategoryTree>): string[] =>
  nodes.flatMap((node) => [node.category.id, ...ids(node.children)]);

describe("filterCategoryTree", () => {
  it("returns everything when no filter is set", () => {
    expect(ids(filterCategoryTree(TREE, { status: "ALL", search: "" }))).toEqual(["coffee", "food", "fast", "pizza"]);
  });

  it("keeps the ancestors of a match so the hierarchy stays readable", () => {
    expect(ids(filterCategoryTree(TREE, { status: "ALL", search: "pizza" }))).toEqual(["food", "pizza"]);
  });

  it("filters by status and keeps the parents of matching children", () => {
    expect(ids(filterCategoryTree(TREE, { status: "DEPRECATED", search: "" }))).toEqual(["food", "fast"]);
  });

  it("combines search and status", () => {
    expect(ids(filterCategoryTree(TREE, { status: "ACTIVE", search: "food" }))).toEqual(["food"]);
  });

  it("returns nothing when nothing matches", () => {
    expect(filterCategoryTree(TREE, { status: "ALL", search: "zzz" })).toEqual([]);
  });

  it("counts every node in a tree", () => {
    expect(countNodes(TREE)).toBe(4);
  });
});
