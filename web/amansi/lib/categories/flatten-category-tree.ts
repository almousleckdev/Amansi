import type { CategoryChoice } from "./category-choice";
import type { CategoryTreeNode } from "./category-tree-node";

export function flattenCategoryTree(nodes: CategoryTreeNode[], ancestors: string[] = []): CategoryChoice[] {
  return nodes.flatMap((node) => [
    { id: node.id, name: node.name, path: [...ancestors, node.name].join(" › "), depth: ancestors.length },
    ...flattenCategoryTree(node.children, [...ancestors, node.name]),
  ]);
}
