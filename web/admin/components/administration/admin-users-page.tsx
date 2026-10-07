"use client";

import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2, Plus, Search, UserCog } from "lucide-react";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { SearchField } from "@/components/filters/search-field";
import { PageHeader } from "@/components/layout/page-header";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { AdminUserRolesDialog } from "@/components/administration/admin-user-roles-dialog";
import { CreateAdminUserDialog } from "@/components/administration/create-admin-user-dialog";
import { ResetPasswordDialog } from "@/components/administration/reset-password-dialog";
import { clientFetch } from "@/lib/api/client";
import { activeAdminUserFilterCount, filterAdminUsers, isLocked, rolesInUse } from "@/lib/administration/filter";
import { type AdminUserStatusFilter } from "@/lib/administration/admin-user-status-filter";
import { ADMIN_USERS_KEY, fetchAdminUsers } from "@/lib/administration/queries";
import type { AdminUserSummary } from "@/lib/administration/admin-user-summary";
import { ApiError } from "@/types/api-error";

type Dialogs =
  | { kind: "closed" }
  | { kind: "create" }
  | { kind: "roles"; userId: string }
  | { kind: "reset"; userId: string };

export function AdminUsersPage() {
  const { can, profile } = useAuth();
  const queryClient = useQueryClient();
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<AdminUserStatusFilter | typeof ALL_OPTIONS>(ALL_OPTIONS);
  const [roleFilter, setRoleFilter] = useState<string>(ALL_OPTIONS);
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const [statusChange, setStatusChange] = useState<AdminUserSummary | null>(null);

  const users = useQuery({ queryKey: ADMIN_USERS_KEY, queryFn: fetchAdminUsers });

  const filters = useMemo(
    () => ({ status: statusFilter, roleId: roleFilter, search }),
    [statusFilter, roleFilter, search],
  );
  const visible = useMemo(() => filterAdminUsers(users.data ?? [], filters), [users.data, filters]);
  const roleOptions = useMemo(() => rolesInUse(users.data ?? []).map((role) => ({ value: role.id, label: role.name })), [users.data]);
  const activeCount = activeAdminUserFilterCount(filters);

  function clearFilters() {
    setStatusFilter(ALL_OPTIONS);
    setRoleFilter(ALL_OPTIONS);
    setSearch("");
  }

  const selected =
    dialog.kind === "roles" || dialog.kind === "reset"
      ? (users.data ?? []).find((user) => user.id === dialog.userId) ?? null
      : null;

  const statusMutation = useMutation({
    mutationFn: (user: AdminUserSummary) =>
      clientFetch(`/api/admin-users/${user.id}/${user.status === "ACTIVE" ? "suspend" : "reactivate"}`, { method: "POST" }),
    onSuccess: async () => {
      toast.success("Status updated.");
      await queryClient.invalidateQueries({ queryKey: ADMIN_USERS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the status."),
    onSettled: () => setStatusChange(null),
  });

  const canAssignRoles = can("ROLE_READ") && can("ROLE_ASSIGN");
  const canReset = can("ADMIN_USER_RESET_PASSWORD");
  const canSuspend = can("ADMIN_USER_SUSPEND");
  const showActions = canAssignRoles || canReset || canSuspend;
  const suspending = statusChange?.status === "ACTIVE";

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Admin users"
        description="People who can sign in to this panel, and the roles that decide what they can do."
        actions={
          can("ADMIN_USER_CREATE") ? (
            <Button onClick={() => setDialog({ kind: "create" })}>
              <Plus className="size-4" />
              New admin user
            </Button>
          ) : null
        }
      />

      <FilterBar
        search={<SearchField value={search} onChange={setSearch} placeholder="Username" label="Search admin users" />}
        activeCount={activeCount}
        onClear={clearFilters}
        summary={users.data ? `${visible.length} of ${users.data.length} admin users` : undefined}
      >
        <FilterSelect
          label="Status"
          allLabel="Any status"
          value={statusFilter}
          options={[
            { value: "ACTIVE", label: "Active" },
            { value: "SUSPENDED", label: "Suspended" },
            { value: "LOCKED", label: "Locked" },
          ]}
          onChange={setStatusFilter}
        />
        <FilterSelect label="Role" allLabel="Any role" value={roleFilter} options={roleOptions} onChange={setRoleFilter} />
      </FilterBar>

      {users.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-12 w-full rounded-xl" />
          <Skeleton className="h-12 w-full rounded-xl" />
          <Skeleton className="h-12 w-full rounded-xl" />
        </div>
      ) : null}

      {users.isError ? (
        <ErrorState
          message={users.error instanceof ApiError ? users.error.message : undefined}
          onRetry={() => void users.refetch()}
        />
      ) : null}

      {users.data && users.data.length === 0 ? (
        <EmptyState icon={UserCog} title="No admin users" description="Create the first admin user." />
      ) : null}

      {users.data && users.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Search} title="Nothing found" description="No admin user matches the current filters." />
      ) : null}

      {visible.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Username</TableHead>
                <TableHead>Roles</TableHead>
                <TableHead>Status</TableHead>
                <TableHead>Created</TableHead>
                {showActions ? <TableHead className="text-right">Actions</TableHead> : null}
              </TableRow>
            </TableHeader>
            <TableBody>
              {visible.map((user) => {
                const isSelf = user.id === profile.id;
                return (
                  <TableRow key={user.id}>
                    <TableCell>
                      <div className="font-medium">
                        {user.username}
                        {isSelf ? <span className="ml-2 text-xs font-normal text-muted-foreground">(you)</span> : null}
                      </div>
                      {user.mustChangePassword ? (
                        <div className="text-xs text-muted-foreground">Must change password on next login</div>
                      ) : null}
                    </TableCell>
                    <TableCell>
                      <div className="flex flex-wrap gap-1">
                        {user.roles.length === 0 ? <span className="text-sm text-muted-foreground">No roles</span> : null}
                        {user.roles.map((role) => (
                          <Badge key={role.id} variant="secondary">
                            {role.name}
                          </Badge>
                        ))}
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="flex flex-wrap gap-1">
                        <Badge variant={user.status === "ACTIVE" ? "default" : "secondary"}>
                          {user.status === "ACTIVE" ? "Active" : "Suspended"}
                        </Badge>
                        {isLocked(user) ? <Badge variant="secondary">Locked</Badge> : null}
                      </div>
                    </TableCell>
                    <TableCell className="text-muted-foreground">{new Date(user.createdAt).toLocaleDateString()}</TableCell>
                    {showActions ? (
                      <TableCell>
                        <div className="flex justify-end gap-2">
                          {canAssignRoles && !isSelf ? (
                            <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "roles", userId: user.id })}>
                              Roles
                            </Button>
                          ) : null}
                          {canReset && !isSelf ? (
                            <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "reset", userId: user.id })}>
                              Reset password
                            </Button>
                          ) : null}
                          {canSuspend && !isSelf ? (
                            <Button size="sm" variant="outline" onClick={() => setStatusChange(user)}>
                              {user.status === "ACTIVE" ? "Suspend" : "Reactivate"}
                            </Button>
                          ) : null}
                        </div>
                      </TableCell>
                    ) : null}
                  </TableRow>
                );
              })}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {dialog.kind === "create" ? <CreateAdminUserDialog onClose={() => setDialog({ kind: "closed" })} /> : null}
      {dialog.kind === "roles" && selected ? (
        <AdminUserRolesDialog user={selected} onClose={() => setDialog({ kind: "closed" })} />
      ) : null}
      {dialog.kind === "reset" && selected ? (
        <ResetPasswordDialog key={selected.id} user={selected} onClose={() => setDialog({ kind: "closed" })} />
      ) : null}

      <AlertDialog open={statusChange !== null} onOpenChange={(open) => !open && setStatusChange(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{suspending ? "Suspend this admin user?" : "Reactivate this admin user?"}</AlertDialogTitle>
            <AlertDialogDescription>
              {suspending
                ? `${statusChange?.username} will no longer be able to sign in until they are reactivated.`
                : `${statusChange?.username} will be able to sign in again.`}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={statusMutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={statusMutation.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (statusChange) statusMutation.mutate(statusChange);
              }}
            >
              {statusMutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {suspending ? "Suspend" : "Reactivate"}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
