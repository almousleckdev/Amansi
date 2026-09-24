export type RoleRef = { id: string; name: string };

export type AdminUserSummary = {
  id: string;
  username: string;
  status: "ACTIVE" | "SUSPENDED";
  mustChangePassword: boolean;
  lockedUntil: string | null;
  createdAt: string;
  roles: RoleRef[];
};

export type AdminRole = {
  id: string;
  name: string;
  description: string | null;
  permissions: string[];
};

export type AuditLogEntry = {
  id: string;
  actorId: string;
  actorUsername: string | null;
  action: string;
  resourceType: string;
  resourceId: string | null;
  result: "SUCCESS" | "FAILURE";
  occurredAt: string;
  correlationId: string | null;
};

export type AuditLogPage = {
  entries: AuditLogEntry[];
  total: number;
  page: number;
  size: number;
};

export const SUPER_ADMIN_ROLE_NAME = "SUPER_ADMIN";
