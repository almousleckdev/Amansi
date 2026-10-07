import type { AdminUserStatusFilter } from "./admin-user-status-filter";

export type AdminUserFilters = {
  status: AdminUserStatusFilter | "ALL";
  roleId: string;
  search: string;
};
