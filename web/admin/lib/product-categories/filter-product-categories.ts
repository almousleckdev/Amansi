import type { CategoryStatus } from "@/lib/categories/category-status";
import type { ProductCategory } from "./product-category";

export function filterProductCategories(
  categories: ProductCategory[],
  filters: { status: CategoryStatus | "ALL"; search: string },
): ProductCategory[] {
  const term = filters.search.trim().toLowerCase();
  return categories.filter(
    (category) =>
      (filters.status === "ALL" || category.status === filters.status) &&
      (term === "" || category.name.toLowerCase().includes(term)),
  );
}
