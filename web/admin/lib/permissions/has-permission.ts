import type { Permission } from "./permission";

export function hasPermission(granted: readonly Permission[], required?: Permission | Permission[]): boolean {
  if (!required) return true;
  const requiredList = Array.isArray(required) ? required : [required];
  if (requiredList.length === 0) return true;
  return requiredList.some((permission) => granted.includes(permission));
}
