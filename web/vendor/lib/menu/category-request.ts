import type { CategoryRequestStatus } from "./category-request-status";

export type CategoryRequest = {
  id: string;
  kind: "PRODUCT" | "BUSINESS";
  name: string;
  status: CategoryRequestStatus;
  reviewNote: string | null;
  createdAt: string;
};
