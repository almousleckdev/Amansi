import { PERMISSIONS, type Permission } from "@/lib/permissions/permission";

const AREAS: { prefix: string; label: string }[] = [
  { prefix: "BUSINESS_", label: "Vendors" },
  { prefix: "DRIVER_", label: "Drivers" },
  { prefix: "CATEGORY_", label: "Catalog" },
  { prefix: "ADMIN_USER_", label: "Admin users" },
  { prefix: "ROLE_", label: "Roles" },
  { prefix: "AUDIT_LOG_", label: "Audit log" },
  { prefix: "REFERRAL_", label: "Referrals" },
];

export type PermissionGroup = { label: string; permissions: { value: Permission; label: string }[] };

function humanize(permission: string, prefix: string): string {
  const words = permission.slice(prefix.length).toLowerCase().replaceAll("_", " ");
  return words.charAt(0).toUpperCase() + words.slice(1);
}

export function groupPermissions(): PermissionGroup[] {
  return AREAS.map(({ prefix, label }) => ({
    label,
    permissions: PERMISSIONS.filter((permission) => permission.startsWith(prefix)).map((permission) => ({
      value: permission,
      label: humanize(permission, prefix),
    })),
  })).filter((group) => group.permissions.length > 0);
}

export function permissionLabel(permission: string): string {
  const area = AREAS.find(({ prefix }) => permission.startsWith(prefix));
  return area ? `${area.label}: ${humanize(permission, area.prefix)}` : permission;
}
