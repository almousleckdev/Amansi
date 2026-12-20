import type { Permission } from "@/lib/permissions/permission";
import type { BusinessStatus } from "./business-status";
import type { VendorAction } from "./vendor-action";

export const STATUS_LABELS: Record<BusinessStatus, string> = {
  PENDING_REVIEW: "Pending review",
  REJECTED: "Rejected",
  ACTIVE: "Active",
  SUSPENDED: "Suspended",
  DEACTIVATED: "Deactivated",
  DELETED: "Deleted",
};

export const BUSINESS_TYPE_LABELS: Record<string, string> = {
  RESTAURANT: "Restaurant",
  FAST_FOOD: "Fast food",
  COFFEE_SHOP: "Coffee shop",
  BAKERY_PATISSERIE: "Bakery & pâtisserie",
  DESSERT_SHOP: "Dessert shop",
  FOOD_TRUCK: "Food truck",
  GROCERY_STORE: "Grocery store",
  FRESH_MARKET: "Fresh market",
  FLORIST_GIFT_SHOP: "Florist or gift shop",
  OTHER: "Other",
};

export const ACTIONS_BY_STATUS: Record<BusinessStatus, VendorAction[]> = {
  PENDING_REVIEW: ["approve", "reject"],
  REJECTED: ["delete"],
  ACTIVE: ["suspend", "deactivate", "delete"],
  SUSPENDED: ["reactivate", "deactivate", "delete"],
  DEACTIVATED: ["delete"],
  DELETED: [],
};

export const REASON_ACTIONS: ReadonlySet<VendorAction> = new Set(["reject", "suspend", "deactivate", "delete"]);

export const REASON_PROMPTS: Partial<Record<VendorAction, { label: string; placeholder: string }>> = {
  reject: {
    label: "Reason shown to the vendor",
    placeholder: "e.g. The business certificate is expired. Please register again with a valid certificate.",
  },
  suspend: {
    label: "Reason shown to the vendor",
    placeholder: "e.g. Repeated customer complaints are under investigation.",
  },
  deactivate: {
    label: "Reason shown to the vendor",
    placeholder: "e.g. The business has closed permanently.",
  },
  delete: {
    label: "Reason (kept in the audit log, not shown to the vendor)",
    placeholder: "e.g. Fraudulent registration.",
  },
};

export const ACTION_PERMISSIONS: Record<VendorAction, Permission> = {
  approve: "BUSINESS_APPROVE",
  reject: "BUSINESS_REJECT",
  suspend: "BUSINESS_SUSPEND",
  reactivate: "BUSINESS_REACTIVATE",
  deactivate: "BUSINESS_DEACTIVATE",
  delete: "BUSINESS_DELETE",
};

export const ACTION_COPY: Record<
  VendorAction,
  { label: string; title: string; description: string; destructive: boolean }
> = {
  approve: {
    label: "Approve application",
    title: "Approve this application?",
    description: "The vendor gains access to the dashboard and can start operating on Naddina.",
    destructive: false,
  },
  reject: {
    label: "Reject",
    title: "Reject this application?",
    description: "The vendor is told the reason below and cannot access the dashboard.",
    destructive: true,
  },
  suspend: {
    label: "Suspend",
    title: "Suspend this vendor?",
    description: "The vendor loses access to the dashboard until it is reactivated. They are shown the reason below.",
    destructive: true,
  },
  reactivate: {
    label: "Reactivate",
    title: "Reactivate this vendor?",
    description: "The vendor regains access to the dashboard.",
    destructive: false,
  },
  deactivate: {
    label: "Deactivate",
    title: "Deactivate this vendor?",
    description:
      "This ends the vendor's presence on Naddina and cannot be undone from this panel. They are shown the reason below.",
    destructive: true,
  },
  delete: {
    label: "Delete",
    title: "Delete this vendor?",
    description:
      "The vendor and all of its staff can no longer sign in, and it disappears from the default list. Its data is kept for the record. This cannot be undone from this panel.",
    destructive: true,
  },
};
