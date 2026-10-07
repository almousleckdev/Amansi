"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus, ShieldCheck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { FilterBar } from "@/components/filters/filter-bar";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { CreateRoleDialog } from "@/components/administration/create-role-dialog";
import { RolePermissionsSheet } from "@/components/administration/role-permissions-sheet";
import { filterRoles } from "@/lib/administration/filter";
import { ADMIN_ROLES_KEY, fetchAdminRoles } from "@/lib/administration/queries";
import { SUPER_ADMIN_ROLE_NAME } from "@/lib/administration/types";
import { PERMISSIONS } from "@/lib/permissions/permission";
import { ApiError } from "@/types/api-error";

export function RolesPage() {
  const { can } = useAuth();
  const [isCreating, setIsCreating] = useState(false);
  const [search, setSearch] = useState("");
  const [openRoleId, setOpenRoleId] = useState<string | null>(null);

  const roles = useQuery({ queryKey: ADMIN_ROLES_KEY, queryFn: fetchAdminRoles });
  const visible = useMemo(
    () => filterRoles(roles.data ?? [], search).sort((left, right) => left.name.localeCompare(right.name)),
    [roles.data, search],
  );
  const openRole = (roles.data ?? []).find((role) => role.id === openRoleId) ?? null;

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Roles & permissions"
        description="A role is a named set of permissions. Give admin users the roles that match their job."
        actions={
          can("ROLE_CREATE") ? (
            <Button onClick={() => setIsCreating(true)}>
              <Plus className="size-4" />
              New role
            </Button>
          ) : null
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Role name or description" label="Search roles" />}
        activeCount={search.trim() !== "" ? 1 : 0}
        onClear={() => setSearch("")}
        summary={roles.data ? `${visible.length} of ${roles.data.length} roles` : undefined}
      />

      {roles.isLoading ? (
        <div className="grid gap-3 sm:grid-cols-2">
          <Skeleton className="h-28 w-full rounded-xl" />
          <Skeleton className="h-28 w-full rounded-xl" />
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

      {roles.data && roles.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={ShieldCheck} title="No role found" description="No role matches your search." />
      ) : null}

      <ul className="grid gap-3 sm:grid-cols-2">
        {visible.map((role) => (
            <li key={role.id}>
              <button
                type="button"
                onClick={() => setOpenRoleId(role.id)}
                className="flex h-full w-full flex-col gap-2 rounded-2xl border bg-card p-4 text-left transition-colors hover:bg-muted/40"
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
