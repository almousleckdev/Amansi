import type { AdminRole } from "./admin-role";
import type { AdminUserSummary } from "./admin-user-summary";
import type { RoleRef } from "./role-ref";
import type { AdminUserFilters } from "./admin-user-filters";

export function isLocked(user: AdminUserSummary, now = Date.now()): boolean {
  return user.lockedUntil !== null && new Date(user.lockedUntil).getTime() > now;
}

export function filterAdminUsers(users: AdminUserSummary[], filters: AdminUserFilters, now = Date.now()): AdminUserSummary[] {
  const term = filters.search.trim().toLowerCase();
  return users.filter((user) => {
    const statusMatches =
      filters.status === "ALL" ||
      (filters.status === "LOCKED" ? isLocked(user, now) : user.status === filters.status);
    return (
      statusMatches &&
      (filters.roleId === "ALL" || user.roles.some((role) => role.id === filters.roleId)) &&
      (term === "" || user.username.toLowerCase().includes(term))
    );
  });
}

export function rolesInUse(users: AdminUserSummary[]): RoleRef[] {
  const byId = new Map<string, RoleRef>();
  for (const user of users) for (const role of user.roles) byId.set(role.id, role);
  return [...byId.values()].sort((left, right) => left.name.localeCompare(right.name));
}

export function activeAdminUserFilterCount(filters: AdminUserFilters): number {
  return (filters.status !== "ALL" ? 1 : 0) + (filters.roleId !== "ALL" ? 1 : 0) + (filters.search.trim() !== "" ? 1 : 0);
}

export function filterRoles(roles: AdminRole[], search: string): AdminRole[] {
  const term = search.trim().toLowerCase();
  return roles.filter(
    (role) => term === "" || role.name.toLowerCase().includes(term) || (role.description ?? "").toLowerCase().includes(term),
  );
}
