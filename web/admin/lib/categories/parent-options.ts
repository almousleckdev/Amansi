import type { CategoryNode } from "./category-node";
import type { ParentOption } from "./parent-option";

export function parentOptions(tree: CategoryNode[], editingId: string | null, currentParentId: string | null): ParentOption[] {
  const options: ParentOption[] = [];
  const visit = (nodes: CategoryNode[], depth: number) => {
    for (const { category, children } of nodes) {
      if (category.id === editingId) continue;
      if (category.status === "ACTIVE" || category.id === currentParentId) {
        options.push({ id: category.id, label: `${"— ".repeat(depth)}${category.name}` });
      }
      visit(children, depth + 1);
    }
  };
  visit(tree, 0);
  return options;
}
