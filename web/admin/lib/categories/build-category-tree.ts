import type { CategoryNode } from "./category-node";
import type { ManagedCategory } from "./managed-category";

function byPosition(left: ManagedCategory, right: ManagedCategory): number {
  return left.displayOrder - right.displayOrder || left.name.localeCompare(right.name);
}

export function buildCategoryTree(categories: ManagedCategory[]): CategoryNode[] {
  const known = new Set(categories.map((category) => category.id));
  const childrenByParent = new Map<string | null, ManagedCategory[]>();
  for (const category of categories) {
    const parent = category.parentId !== null && known.has(category.parentId) ? category.parentId : null;
    childrenByParent.set(parent, [...(childrenByParent.get(parent) ?? []), category]);
  }

  const nodesOf = (parent: string | null): CategoryNode[] =>
    (childrenByParent.get(parent) ?? []).sort(byPosition).map((category) => ({ category, children: nodesOf(category.id) }));

  return nodesOf(null);
}
