import { clientFetch } from "@/lib/api/client";
import type { AdminRole } from "./admin-role";
import type { AdminUserSummary } from "./admin-user-summary";

export const ADMIN_USERS_KEY = ["administration", "admin-users"] as const;
export const ADMIN_ROLES_KEY = ["administration", "roles"] as const;

export const fetchAdminUsers = () => clientFetch<AdminUserSummary[]>("/api/admin-users");
export const fetchAdminRoles = () => clientFetch<AdminRole[]>("/api/admin-roles");
