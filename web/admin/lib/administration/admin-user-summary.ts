import type { RoleRef } from "./role-ref";

export type AdminUserSummary = {
  id: string;
  username: string;
  status: "ACTIVE" | "SUSPENDED";
  mustChangePassword: boolean;
  lockedUntil: string | null;
  createdAt: string;
  roles: RoleRef[];
};
