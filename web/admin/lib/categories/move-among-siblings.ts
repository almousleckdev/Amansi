import type { CategoryNode } from "./category-node";

export type MoveDirection = "up" | "down";

export function moveAmongSiblings(siblings: CategoryNode[], categoryId: string, direction: MoveDirection): string[] | null {
  const ids = siblings.map((node) => node.category.id);
  const index = ids.indexOf(categoryId);
  const target = direction === "up" ? index - 1 : index + 1;
  if (index === -1 || target < 0 || target >= ids.length) return null;
  [ids[index], ids[target]] = [ids[target], ids[index]];
  return ids;
}
