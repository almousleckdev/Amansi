"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { ADMIN_ROLES_KEY, ADMIN_USERS_KEY, fetchAdminRoles } from "@/lib/administration/queries";
import type { AdminUserSummary } from "@/lib/administration/admin-user-summary";
import { ApiError } from "@/types/api-error";

export function AdminUserRolesDialog({ user, onClose }: { user: AdminUserSummary; onClose: () => void }) {
  const queryClient = useQueryClient();
  const roles = useQuery({ queryKey: ADMIN_ROLES_KEY, queryFn: fetchAdminRoles });

  const mutation = useMutation({
    mutationFn: ({ roleId, assign }: { roleId: string; assign: boolean }) =>
      clientFetch(`/api/admin-users/${user.id}/roles/${roleId}`, { method: assign ? "POST" : "DELETE" }),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ADMIN_USERS_KEY }),
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not change the role."),
  });

  const assignedRoleIds = new Set(user.roles.map((role) => role.id));

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Roles for {user.username}</DialogTitle>
          <DialogDescription>Their access is the combination of every role they hold.</DialogDescription>
        </DialogHeader>

        {roles.isLoading ? <Skeleton className="h-32 w-full" /> : null}

        {roles.isError ? (
          <ErrorState
            message={roles.error instanceof ApiError ? roles.error.message : undefined}
            onRetry={() => void roles.refetch()}
          />
        ) : null}

        {roles.data && roles.data.length === 0 ? (
          <p className="text-sm text-muted-foreground">No roles exist yet. Create one under Roles &amp; Permissions.</p>
        ) : null}

        <ul className="flex max-h-72 flex-col gap-1 overflow-y-auto">
          {(roles.data ?? []).map((role) => (
            <li key={role.id}>
              <label className="flex cursor-pointer items-center gap-3 rounded-md px-2 py-2 text-sm hover:bg-muted">
                <input
                  type="checkbox"
                  checked={assignedRoleIds.has(role.id)}
                  disabled={mutation.isPending}
                  onChange={(event) => mutation.mutate({ roleId: role.id, assign: event.target.checked })}
                />
                <span>
                  <span className="font-medium">{role.name}</span>
                  {role.description ? <span className="block text-xs text-muted-foreground">{role.description}</span> : null}
                </span>
              </label>
            </li>
          ))}
        </ul>

        <DialogFooter>
          <Button onClick={onClose}>Done</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
