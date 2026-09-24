export const PERMISSIONS = [
  "BUSINESS_READ",
  "BUSINESS_APPROVE",
  "BUSINESS_REJECT",
  "BUSINESS_SUSPEND",
  "BUSINESS_REACTIVATE",
  "BUSINESS_DEACTIVATE",
  "DRIVER_READ",
  "DRIVER_APPROVE",
  "DRIVER_REJECT",
  "DRIVER_SUSPEND",
  "CUSTOMER_READ",
  "CATEGORY_READ",
  "CATEGORY_CREATE",
  "CATEGORY_UPDATE",
  "CATEGORY_DEPRECATE",
  "CATEGORY_SUGGESTION_REVIEW",
  "ADMIN_USER_READ",
  "ADMIN_USER_CREATE",
  "ADMIN_USER_SUSPEND",
  "ROLE_READ",
  "ROLE_CREATE",
  "ROLE_UPDATE",
  "ROLE_ASSIGN",
  "AUDIT_LOG_READ",
] as const;

export type Permission = (typeof PERMISSIONS)[number];

export function isPermission(value: string): value is Permission {
  return (PERMISSIONS as readonly string[]).includes(value);
}
