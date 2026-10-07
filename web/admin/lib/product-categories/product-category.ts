import type { CategoryStatus } from "@/lib/categories/category-status";

export type ProductCategory = {
  id: string;
  name: string;
  displayOrder: number;
  status: CategoryStatus;
  logoUrl: string | null;
};
