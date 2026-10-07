import { describe, expect, it } from "vitest";
import { buildCategoryTree } from "./build-category-tree";
import { parentOptions } from "./parent-options";
import type { ManagedCategory } from "./managed-category";

function category(id: string, parentId: string | null, status: "ACTIVE" | "DEPRECATED" = "ACTIVE"): ManagedCategory {
  return { id, parentId, name: id, displayOrder: 1, status } as ManagedCategory;
}

const TREE = buildCategoryTree([
  category("food", null),
  category("pizza", "food"),
  category("thin", "pizza"),
  category("old", null, "DEPRECATED"),
]);

describe("parentOptions", () => {
  it("lists active categories with their depth shown by dashes", () => {
    expect(parentOptions(TREE, null, null).map((option) => option.label)).toEqual(["food", "— pizza", "— — thin"]);
  });

  it("excludes the category being edited and everything under it", () => {
    expect(parentOptions(TREE, "pizza", null).map((option) => option.id)).toEqual(["food"]);
  });

  it("keeps the current parent even when it is deprecated", () => {
    expect(parentOptions(TREE, "x", "old").map((option) => option.id)).toContain("old");
  });
});
