"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2, Plus, Users } from "lucide-react";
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
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import { Badge } from "@/components/ui/badge";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { StaffInviteDialog, ROLE_LABELS } from "@/components/restaurant/staff-invite-dialog";
import { StaffPasswordResetDialog } from "@/components/restaurant/staff-password-reset-dialog";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { STAFF_KEY, fetchStaff } from "@/lib/restaurant/queries";
import type { StaffMember } from "@/lib/restaurant/staff-member";
import { ApiError } from "@/types/api-error";

type Dialogs =
  | { kind: "closed" }
  | { kind: "invite" }
  | { kind: "role"; member: StaffMember }
  | { kind: "toggle"; member: StaffMember }
  | { kind: "reset"; member: StaffMember }
  | { kind: "remove"; member: StaffMember };

export function StaffPage() {
  const { can, profile } = useAuth();
  const queryClient = useQueryClient();
  const [dialog, setDialog] = useState<Dialogs>({ kind: "closed" });
  const [newRole, setNewRole] = useState<"STAFF" | "MANAGER">("STAFF");

  const canManage = can("STAFF_MANAGE");
  const canAssignRoles = can("STAFF_ROLE_ASSIGN");
  const staff = useQuery({ queryKey: STAFF_KEY, queryFn: fetchStaff });

  function mayManage(member: StaffMember): boolean {
    if (member.role === "OWNER" || member.id === profile.staffAccountId) return false;
    return canAssignRoles || member.role === "STAFF";
  }

  const roleMutation = useMutation({
    mutationFn: ({ member, role }: { member: StaffMember; role: "STAFF" | "MANAGER" }) =>
      clientFetch(`/api/restaurant/staff/${member.id}/role`, { method: "PUT", body: { role } }),
    onSuccess: async () => {
      toast.success("Role updated.");
      await queryClient.invalidateQueries({ queryKey: STAFF_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the role."),
    onSettled: () => setDialog({ kind: "closed" }),
  });

  const toggleMutation = useMutation({
    mutationFn: (member: StaffMember) =>
      clientFetch(`/api/restaurant/staff/${member.id}/${member.active ? "deactivate" : "reactivate"}`, { method: "POST" }),
    onSuccess: async () => {
      toast.success("Staff member updated.");
      await queryClient.invalidateQueries({ queryKey: STAFF_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the staff member."),
    onSettled: () => setDialog({ kind: "closed" }),
  });

  const removeMutation = useMutation({
    mutationFn: (member: StaffMember) => clientFetch(`/api/restaurant/staff/${member.id}`, { method: "DELETE" }),
    onSuccess: async () => {
      toast.success("Staff member removed.");
      await queryClient.invalidateQueries({ queryKey: STAFF_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not remove the staff member."),
    onSettled: () => setDialog({ kind: "closed" }),
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Staff"
        description="People who can sign in to this dashboard and what they can do."
        actions={canManage ? (
          <Button onClick={() => setDialog({ kind: "invite" })}>
            <Plus className="size-4" />
            Add staff member
          </Button>
        ) : null}
      />

      <div className="rounded-2xl border border-attention/40 bg-attention-soft/50 p-4 text-sm text-muted-foreground">
        <p>
          <span className="font-medium text-foreground">Owner</span> can do everything.{" "}
          <span className="font-medium text-foreground">Manager</span> manages the menu, locations, profile and staff members.{" "}
          <span className="font-medium text-foreground">Staff</span> can view the menu and locations and handle orders.
        </p>
      </div>

      {staff.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-12 w-full rounded-xl" />
          <Skeleton className="h-12 w-full rounded-xl" />
        </div>
      ) : null}

      {staff.isError ? (
        <ErrorState
          message={staff.error instanceof ApiError ? staff.error.message : undefined}
          onRetry={() => void staff.refetch()}
        />
      ) : null}

      {staff.data && staff.data.length === 0 ? (
        <EmptyState icon={Users} title="No staff yet" description="Add a staff member to give them access." />
      ) : null}

      {staff.data && staff.data.length > 0 ? (
        <div className="overflow-hidden rounded-2xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Phone</TableHead>
                <TableHead>Role</TableHead>
                <TableHead>Status</TableHead>
                {canManage ? <TableHead className="text-right">Actions</TableHead> : null}
              </TableRow>
            </TableHeader>
            <TableBody>
              {staff.data.map((member) => (
                <TableRow key={member.id}>
                  <TableCell className="font-medium">
                    <span className="flex items-center gap-3">
                      <Avatar className="size-8">
                        <AvatarFallback className="text-xs">{member.phoneNumber.slice(-2)}</AvatarFallback>
                      </Avatar>
                      <span>
                        {member.phoneNumber}
                        {member.id === profile.staffAccountId ? <span className="ml-2 text-xs text-muted-foreground">(you)</span> : null}
                      </span>
                    </span>
                  </TableCell>
                  <TableCell>{ROLE_LABELS[member.role]}</TableCell>
                  <TableCell>
                    <Badge variant={member.active ? "default" : "secondary"}>{member.active ? "Active" : "Deactivated"}</Badge>
                  </TableCell>
                  {canManage ? (
                    <TableCell>
                      <div className="flex justify-end gap-2">
                        {canAssignRoles && member.role !== "OWNER" ? (
                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => {
                              setNewRole(member.role === "MANAGER" ? "MANAGER" : "STAFF");
                              setDialog({ kind: "role", member });
                            }}
                          >
                            Change role
                          </Button>
                        ) : null}
                        {mayManage(member) ? (
                          <>
                            <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "toggle", member })}>
                              {member.active ? "Deactivate" : "Reactivate"}
                            </Button>
                            <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "reset", member })}>
                              Reset password
                            </Button>
                            <Button size="sm" variant="outline" onClick={() => setDialog({ kind: "remove", member })}>
                              Remove
                            </Button>
                          </>
                        ) : null}
                      </div>
                    </TableCell>
                  ) : null}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {dialog.kind === "invite" ? <StaffInviteDialog canInviteManagers={canAssignRoles} onClose={() => setDialog({ kind: "closed" })} /> : null}

      {dialog.kind === "reset" ? (
        <StaffPasswordResetDialog member={dialog.member} onClose={() => setDialog({ kind: "closed" })} />
      ) : null}

      {dialog.kind === "role" ? (
        <Dialog open onOpenChange={(open) => !open && !roleMutation.isPending && setDialog({ kind: "closed" })}>
          <DialogContent>
            <DialogHeader>
              <DialogTitle>Change role</DialogTitle>
              <DialogDescription>{dialog.member.phoneNumber}</DialogDescription>
            </DialogHeader>
            <Select value={newRole} onValueChange={(value) => setNewRole(value as "STAFF" | "MANAGER")}>
              <SelectTrigger className="data-[size=default]:h-11 w-full">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="STAFF">Staff</SelectItem>
                <SelectItem value="MANAGER">Manager</SelectItem>
              </SelectContent>
            </Select>
            <DialogFooter>
              <Button variant="outline" onClick={() => setDialog({ kind: "closed" })} disabled={roleMutation.isPending}>
                Cancel
              </Button>
              <Button
                disabled={roleMutation.isPending || newRole === dialog.member.role}
                onClick={() => roleMutation.mutate({ member: dialog.member, role: newRole })}
              >
                {roleMutation.isPending ? <Loader2 className="animate-spin" /> : null}
                Save role
              </Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      ) : null}

      <AlertDialog open={dialog.kind === "toggle"} onOpenChange={(open) => !open && setDialog({ kind: "closed" })}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              {dialog.kind === "toggle" && !dialog.member.active ? "Reactivate this staff member?" : "Deactivate this staff member?"}
            </AlertDialogTitle>
            <AlertDialogDescription>
              {dialog.kind === "toggle" && !dialog.member.active
                ? "They will be able to sign in again."
                : "Deactivating blocks this staff member from signing in and ends their access. Reactivate them at any time to unblock them."}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={toggleMutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={toggleMutation.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (dialog.kind === "toggle") toggleMutation.mutate(dialog.member);
              }}
            >
              {toggleMutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {dialog.kind === "toggle" && !dialog.member.active ? "Reactivate" : "Deactivate"}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog open={dialog.kind === "remove"} onOpenChange={(open) => !open && setDialog({ kind: "closed" })}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Remove this staff member?</AlertDialogTitle>
            <AlertDialogDescription>
              {dialog.kind === "remove"
                ? `${dialog.member.phoneNumber} will be removed from your team and can no longer sign in. Their phone number can be used again for a new staff account. This cannot be undone.`
                : ""}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={removeMutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={removeMutation.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (dialog.kind === "remove") removeMutation.mutate(dialog.member);
              }}
            >
              {removeMutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Remove
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
