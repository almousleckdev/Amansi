import type { CategoryStatus } from "./category-status";
import type { CategoryNode } from "./category-node";

export type CategoryTreeFilters = {
  status: CategoryStatus | "ALL";
  search: string;
};

export function isFiltering(filters: CategoryTreeFilters): boolean {
  return filters.status !== "ALL" || filters.search.trim() !== "";
}

function matches(node: CategoryNode, filters: CategoryTreeFilters): boolean {
  const term = filters.search.trim().toLowerCase();
  const { category } = node;
  return (
    (filters.status === "ALL" || category.status === filters.status) &&
    (term === "" ||
      category.name.toLowerCase().includes(term) ||
      category.slug.toLowerCase().includes(term) ||
      (category.description ?? "").toLowerCase().includes(term))
  );
}

export function filterCategoryTree(nodes: CategoryNode[], filters: CategoryTreeFilters): CategoryNode[] {
  if (!isFiltering(filters)) return nodes;
  return nodes.flatMap((node) => {
    const children = filterCategoryTree(node.children, filters);
    return matches(node, filters) || children.length > 0 ? [{ category: node.category, children }] : [];
  });
}

export function countNodes(nodes: CategoryNode[]): number {
  return nodes.reduce((total, node) => total + 1 + countNodes(node.children), 0);
}
