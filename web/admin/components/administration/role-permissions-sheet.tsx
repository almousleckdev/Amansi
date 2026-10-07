"use client";

import { useMemo, useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { groupPermissions } from "@/lib/administration/permission-groups";
import { ADMIN_ROLES_KEY } from "@/lib/administration/queries";
import { SUPER_ADMIN_ROLE_NAME } from "@/lib/administration/types";
import { type AdminRole } from "@/lib/administration/admin-role";
import { ApiError } from "@/types/api-error";

function PermissionChecklist({ role, onSaved }: { role: AdminRole; onSaved: () => void }) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const groups = useMemo(() => groupPermissions(), []);
  const [selected, setSelected] = useState<Set<string>>(() => new Set(role.permissions));

  const isProtected = role.name === SUPER_ADMIN_ROLE_NAME;
  const readOnly = isProtected || !can("ROLE_UPDATE");
  const unchanged = selected.size === role.permissions.length && role.permissions.every((permission) => selected.has(permission));

  const mutation = useMutation({
    mutationFn: () =>
      clientFetch(`/api/admin-roles/${role.id}/permissions`, { method: "PUT", body: { permissions: [...selected] } }),
    onSuccess: async () => {
      toast.success("Permissions saved.");
      await queryClient.invalidateQueries({ queryKey: ADMIN_ROLES_KEY });
      onSaved();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the permissions."),
  });

  function toggle(permission: string, checked: boolean) {
    setSelected((current) => {
      const next = new Set(current);
      if (checked) next.add(permission);
      else next.delete(permission);
      return next;
    });
  }

  function toggleGroup(values: string[], checked: boolean) {
    setSelected((current) => {
      const next = new Set(current);
      values.forEach((value) => (checked ? next.add(value) : next.delete(value)));
      return next;
    });
  }

  return (
    <div className="flex flex-col gap-4 px-4 pb-6">
      {isProtected ? (
        <p className="rounded-lg border border-dashed p-3 text-sm text-muted-foreground">
          The {SUPER_ADMIN_ROLE_NAME} role always holds every permission and cannot be changed.
        </p>
      ) : null}

      {groups.map((group) => {
        const values = group.permissions.map((permission) => permission.value);
        const allSelected = values.every((value) => selected.has(value));
        return (
          <section key={group.label} className="rounded-lg border p-4">
            <div className="mb-2 flex items-center justify-between">
              <h3 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">{group.label}</h3>
              {!readOnly ? (
                <button
                  type="button"
                  className="text-xs text-muted-foreground underline-offset-2 hover:underline"
                  onClick={() => toggleGroup(values, !allSelected)}
                >
                  {allSelected ? "Clear all" : "Select all"}
                </button>
              ) : null}
            </div>
            <ul className="grid gap-1 sm:grid-cols-2">
              {group.permissions.map((permission) => (
                <li key={permission.value}>
                  <label className="flex cursor-pointer items-center gap-2 rounded-md px-2 py-1.5 text-sm hover:bg-muted">
                    <input
                      type="checkbox"
                      checked={selected.has(permission.value)}
                      disabled={readOnly || mutation.isPending}
                      onChange={(event) => toggle(permission.value, event.target.checked)}
                    />
                    {permission.label}
                  </label>
                </li>
              ))}
            </ul>
          </section>
        );
      })}

      {!readOnly ? (
        <Button className="h-11" disabled={unchanged || mutation.isPending} onClick={() => mutation.mutate()}>
          {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
          Save permissions
        </Button>
      ) : null}
    </div>
  );
}

export function RolePermissionsSheet({ role, onClose }: { role: AdminRole | null; onClose: () => void }) {
  return (
    <Sheet open={role !== null} onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-2xl">
        <SheetHeader>
          <SheetTitle>{role?.name ?? "Role"}</SheetTitle>
          <SheetDescription>{role?.description || "Choose what admins with this role can do."}</SheetDescription>
        </SheetHeader>
        {role ? <PermissionChecklist key={role.id} role={role} onSaved={onClose} /> : null}
      </SheetContent>
    </Sheet>
  );
}
