import type { Permission } from "@/lib/permissions/permission";
import type { BusinessStatus, VendorAction } from "./types";

export const STATUS_LABELS: Record<BusinessStatus, string> = {
  PENDING_REVIEW: "Pending review",
  REJECTED: "Rejected",
  ACTIVE: "Active",
  SUSPENDED: "Suspended",
  DEACTIVATED: "Deactivated",
};

export const BUSINESS_TYPE_LABELS: Record<string, string> = {
  RESTAURANT: "Restaurant",
  FAST_FOOD: "Fast food",
  COFFEE_SHOP: "Coffee shop",
  BAKERY_PATISSERIE: "Bakery & pâtisserie",
  DESSERT_SHOP: "Dessert shop",
  FOOD_TRUCK: "Food truck",
  OTHER: "Other",
};

export const ACTIONS_BY_STATUS: Record<BusinessStatus, VendorAction[]> = {
  PENDING_REVIEW: ["approve", "reject"],
  REJECTED: [],
  ACTIVE: ["suspend", "deactivate"],
  SUSPENDED: ["reactivate", "deactivate"],
  DEACTIVATED: [],
};

export const ACTION_PERMISSIONS: Record<VendorAction, Permission> = {
  approve: "BUSINESS_APPROVE",
  reject: "BUSINESS_REJECT",
  suspend: "BUSINESS_SUSPEND",
  reactivate: "BUSINESS_REACTIVATE",
  deactivate: "BUSINESS_DEACTIVATE",
};

export const ACTION_COPY: Record<
  VendorAction,
  { label: string; title: string; description: string; destructive: boolean }
> = {
  approve: {
    label: "Approve application",
    title: "Approve this application?",
    description: "The vendor gains access to the dashboard and can start operating on Amansi.",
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
    description: "The vendor loses access to the dashboard until it is reactivated.",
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
    description: "This permanently ends the vendor's presence on Amansi. It cannot be undone from this panel.",
    destructive: true,
  },
};
