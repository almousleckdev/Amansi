import type { SupportCategory } from "./support-category";
import type { SupportStatus } from "./support-status";

export type SupportRequest = {
  id: string;
  driverId: string;
  category: SupportCategory;
  deliveryId: string | null;
  message: string;
  status: SupportStatus;
  createdAt: string;
  resolvedAt: string | null;
  resolvedBy: string | null;
};
