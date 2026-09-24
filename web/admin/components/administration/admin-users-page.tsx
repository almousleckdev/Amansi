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
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { AdminUserRolesDialog } from "@/components/administration/admin-user-roles-dialog";
import { CreateAdminUserDialog } from "@/components/administration/create-admin-user-dialog";
import { ResetPasswordDialog } from "@/components/administration/reset-password-dialog";
import { clientFetch } from "@/lib/api/client";
import { ADMIN_USERS_KEY, fetchAdminUsers } from "@/lib/administration/queries";
import type { AdminUserSummary } from "@/lib/administration/types";
import { ApiError } from "@/types/api";

type Dialogs =
  | { kind: "closed" }
  | { kind: "create" }
  | { kind: "roles"; userId: string }
  | { kind: "reset"; userId: string };

function isLocked(user: AdminUserSummary): boolean {
  return user.lockedUntil !== null && new Date(user.lockedUntil).getTime() > Date.now();
}

export function AdminUsersPage() {
  const { can, profile } = useAuth();
  const queryClient = useQueryClient();
  const [search, setSearch] = useState("");
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const [statusChange, setStatusChange] = useState<AdminUserSummary | null>(null);

  const users = useQuery({ queryKey: ADMIN_USERS_KEY, queryFn: fetchAdminUsers });

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return (users.data ?? []).filter((user) => term === "" || user.username.toLowerCase().includes(term));
  }, [users.data, search]);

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
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Admin users</h1>
          <p className="text-sm text-muted-foreground">People who can sign in to this panel, and the roles that decide what they can do.</p>
        </div>
        {can("ADMIN_USER_CREATE") ? (
          <Button onClick={() => setDialog({ kind: "create" })}>
            <Plus className="size-4" />
            New admin user
          </Button>
        ) : null}
      </div>

      <div className="relative w-full sm:w-72">
        <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
        <Input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search by username" className="pl-8" />
      </div>

      {users.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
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
        <EmptyState icon={Search} title="Nothing found" description="No admin user matches your search." />
      ) : null}

      {visible.length > 0 ? (
        <div className="rounded-lg border">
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
