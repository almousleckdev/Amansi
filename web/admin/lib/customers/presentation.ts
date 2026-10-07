import type { Permission } from "@/lib/permissions/permission";
import type { CustomerAccountStatus } from "./customer-account-status";
import type { CustomerAction } from "./customer-action";
import type { CustomerSignInMethod } from "./customer-sign-in-method";

export const SIGN_IN_METHOD_LABELS: Record<CustomerSignInMethod, string> = {
  PHONE: "Phone",
  GOOGLE: "Google",
  APPLE: "Apple",
};

export const CUSTOMER_STATUS_LABELS: Record<CustomerAccountStatus, string> = {
  ACTIVE: "Active",
  BLOCKED: "Blocked",
  DELETED: "Deleted",
};

export const CUSTOMER_ACTIONS_BY_STATUS: Record<CustomerAccountStatus, CustomerAction[]> = {
  ACTIVE: ["block", "delete"],
  BLOCKED: ["unblock", "delete"],
  DELETED: [],
};

export const CUSTOMER_ACTION_PERMISSIONS: Record<CustomerAction, Permission> = {
  block: "CUSTOMER_BLOCK",
  unblock: "CUSTOMER_UNBLOCK",
  delete: "CUSTOMER_DELETE",
};

export const CUSTOMER_ACTIONS_REQUIRING_REASON: ReadonlySet<CustomerAction> = new Set(["block", "delete"]);

export const CUSTOMER_ACTION_COPY: Record<
  CustomerAction,
  { label: string; title: string; description: string; destructive: boolean }
> = {
  block: {
    label: "Block",
    title: "Block this customer?",
    description: "The customer cannot sign in or refresh their session until you unblock them. You can undo this.",
    destructive: true,
  },
  unblock: {
    label: "Unblock",
    title: "Unblock this customer?",
    description: "The customer can sign in again.",
    destructive: false,
  },
  delete: {
    label: "Delete",
    title: "Delete this customer?",
    description:
      "The customer is permanently removed from the app and cannot sign in. Their phone number stays reserved. This cannot be undone from this panel.",
    destructive: true,
  },
};

export const CUSTOMERS_PAGE_SIZE = 20;
