import { describe, expect, it } from "vitest";
import { filterProductCategories } from "./filter-product-categories";
import type { ProductCategory } from "./product-category";

const CATEGORIES = [
  { id: "1", name: "Starters", status: "ACTIVE" },
  { id: "2", name: "Street Starters", status: "DEPRECATED" },
] as ProductCategory[];

describe("filterProductCategories", () => {
  it("combines status and name", () => {
    expect(filterProductCategories(CATEGORIES, { status: "ALL", search: "start" })).toHaveLength(2);
    expect(filterProductCategories(CATEGORIES, { status: "DEPRECATED", search: "start" }).map((item) => item.id)).toEqual(["2"]);
  });
});
