import type { CategoryTreeNode } from "./category-tree-node";

export type SplitVerticals = {
  recommended: CategoryTreeNode[];
  others: CategoryTreeNode[];
};

export function splitVerticalsByBusinessType(verticals: CategoryTreeNode[], businessType: string | undefined): SplitVerticals {
  const recommended = businessType ? verticals.filter((vertical) => vertical.businessTypes.includes(businessType)) : [];
  return { recommended, others: verticals.filter((vertical) => !recommended.includes(vertical)) };
}
