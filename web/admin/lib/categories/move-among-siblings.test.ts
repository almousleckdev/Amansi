import { describe, expect, it } from "vitest";
import { moveAmongSiblings } from "./move-among-siblings";
import type { CategoryNode } from "./category-node";
import type { ManagedCategory } from "./managed-category";

const SIBLINGS: CategoryNode[] = ["a", "b", "c"].map((id) => ({ category: { id } as ManagedCategory, children: [] }));

describe("moveAmongSiblings", () => {
  it("swaps a category with the one above it", () => {
    expect(moveAmongSiblings(SIBLINGS, "b", "up")).toEqual(["b", "a", "c"]);
  });

  it("swaps a category with the one below it", () => {
    expect(moveAmongSiblings(SIBLINGS, "b", "down")).toEqual(["a", "c", "b"]);
  });

  it("cannot move the first up or the last down", () => {
    expect(moveAmongSiblings(SIBLINGS, "a", "up")).toBeNull();
    expect(moveAmongSiblings(SIBLINGS, "c", "down")).toBeNull();
  });

  it("ignores an unknown category", () => {
    expect(moveAmongSiblings(SIBLINGS, "zzz", "up")).toBeNull();
  });
});
