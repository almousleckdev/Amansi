"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus, ShieldCheck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { CreateRoleDialog } from "@/components/administration/create-role-dialog";
import { RolePermissionsSheet } from "@/components/administration/role-permissions-sheet";
import { ADMIN_ROLES_KEY, fetchAdminRoles } from "@/lib/administration/queries";
import { SUPER_ADMIN_ROLE_NAME } from "@/lib/administration/types";
import { PERMISSIONS } from "@/lib/permissions/permission";
import { ApiError } from "@/types/api";

export function RolesPage() {
  const { can } = useAuth();
  const [isCreating, setIsCreating] = useState(false);
  const [openRoleId, setOpenRoleId] = useState<string | null>(null);

  const roles = useQuery({ queryKey: ADMIN_ROLES_KEY, queryFn: fetchAdminRoles });
  const openRole = (roles.data ?? []).find((role) => role.id === openRoleId) ?? null;

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Roles &amp; permissions</h1>
          <p className="text-sm text-muted-foreground">
            A role is a named set of permissions. Give admin users the roles that match their job.
          </p>
        </div>
        {can("ROLE_CREATE") ? (
          <Button onClick={() => setIsCreating(true)}>
            <Plus className="size-4" />
            New role
          </Button>
        ) : null}
      </div>

      {roles.isLoading ? (
        <div className="grid gap-3 sm:grid-cols-2">
          <Skeleton className="h-28 w-full" />
          <Skeleton className="h-28 w-full" />
        </div>
      ) : null}

      {roles.isError ? (
        <ErrorState
          message={roles.error instanceof ApiError ? roles.error.message : undefined}
          onRetry={() => void roles.refetch()}
        />
      ) : null}

      {roles.data && roles.data.length === 0 ? (
        <EmptyState icon={ShieldCheck} title="No roles yet" description="Create a role to group permissions." />
      ) : null}

      <ul className="grid gap-3 sm:grid-cols-2">
        {[...(roles.data ?? [])]
          .sort((left, right) => left.name.localeCompare(right.name))
          .map((role) => (
            <li key={role.id}>
              <button
                type="button"
                onClick={() => setOpenRoleId(role.id)}
                className="flex h-full w-full flex-col gap-2 rounded-lg border p-4 text-left transition-colors hover:bg-muted/40"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="font-medium">{role.name}</span>
                  {role.name === SUPER_ADMIN_ROLE_NAME ? <Badge variant="secondary">Protected</Badge> : null}
                </div>
                <p className="text-sm text-muted-foreground">{role.description || "No description."}</p>
                <p className="text-xs text-muted-foreground">
                  {role.permissions.length} of {PERMISSIONS.length} permissions
                </p>
              </button>
            </li>
          ))}
      </ul>

      {isCreating ? (
        <CreateRoleDialog
          onCreated={(roleId) => {
            setIsCreating(false);
            setOpenRoleId(roleId);
          }}
          onClose={() => setIsCreating(false)}
        />
      ) : null}

      <RolePermissionsSheet role={openRole} onClose={() => setOpenRoleId(null)} />
    </div>
  );
}
