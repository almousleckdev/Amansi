import type { CategoryTreeNode } from "./category-tree-node";

export function categoryIdsUnder(node: CategoryTreeNode): string[] {
  return node.children.flatMap((child) => [child.id, ...categoryIdsUnder(child)]);
}
