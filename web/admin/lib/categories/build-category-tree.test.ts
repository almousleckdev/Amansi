import { describe, expect, it } from "vitest";
import { buildCategoryTree } from "./build-category-tree";
import type { ManagedCategory } from "./managed-category";

function category(id: string, parentId: string | null, displayOrder: number, name = id): ManagedCategory {
  return { id, parentId, displayOrder, name } as ManagedCategory;
}

describe("buildCategoryTree", () => {
  it("nests children under their parent in position order", () => {
    const tree = buildCategoryTree([
      category("pizza", "food", 2),
      category("food", null, 1),
      category("fast", "food", 1),
      category("coffee", null, 2),
    ]);

    expect(tree.map((node) => node.category.id)).toEqual(["food", "coffee"]);
    expect(tree[0].children.map((node) => node.category.id)).toEqual(["fast", "pizza"]);
  });

  it("supports deeper nesting", () => {
    const tree = buildCategoryTree([category("a", null, 1), category("b", "a", 1), category("c", "b", 1)]);

    expect(tree[0].children[0].children[0].category.id).toBe("c");
  });

  it("breaks position ties by name", () => {
    const tree = buildCategoryTree([category("2", null, 1, "Zed"), category("1", null, 1, "Alpha")]);

    expect(tree.map((node) => node.category.name)).toEqual(["Alpha", "Zed"]);
  });

  it("shows a category whose parent is missing at the top level", () => {
    const tree = buildCategoryTree([category("orphan", "gone", 1)]);

    expect(tree.map((node) => node.category.id)).toEqual(["orphan"]);
  });
});
