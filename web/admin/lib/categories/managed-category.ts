import type { BusinessType } from "./business-type";
import type { CategoryStatus } from "./category-status";

export type ManagedCategory = {
  id: string;
  parentId: string | null;
  name: string;
  slug: string;
  description: string | null;
  iconUrl: string | null;
  imageUrl: string | null;
  displayOrder: number;
  status: CategoryStatus;
  createdAt: string;
  updatedAt: string;
  businessTypes: BusinessType[];
  depth: number;
  childCount: number;
  directBusinessCount: number;
  totalBusinessCount: number;
};
