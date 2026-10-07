import type { SupportCategory } from "./support-category";
import type { SupportStatus } from "./support-status";

export const SUPPORT_PAGE_SIZE = 20;

export const SUPPORT_CATEGORY_LABELS: Record<SupportCategory, string> = {
  DELIVERY_ISSUE: "Delivery problem",
  CUSTOMER_ISSUE: "Customer problem",
  RESTAURANT_ISSUE: "Restaurant problem",
  ACCIDENT: "Accident or emergency",
  LOST_ORDER: "Lost order",
  OTHER: "Something else",
};

export const SUPPORT_STATUS_LABELS: Record<SupportStatus, string> = {
  OPEN: "To handle",
  RESOLVED: "Resolved",
};

export const SUPPORT_STATUS_OPTIONS = (Object.keys(SUPPORT_STATUS_LABELS) as SupportStatus[]).map((value) => ({
  value,
  label: SUPPORT_STATUS_LABELS[value],
}));
