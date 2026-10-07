import type { ManagedCategory } from "./managed-category";

export type CategoryNode = {
  category: ManagedCategory;
  children: CategoryNode[];
};
