"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2, RefreshCw } from "lucide-react";
import { z } from "zod";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { ADMIN_ROLES_KEY, ADMIN_USERS_KEY, fetchAdminRoles } from "@/lib/administration/queries";
import { generateTemporaryPassword } from "@/lib/administration/temporary-password";
import { ApiError } from "@/types/api-error";

const createAdminUserSchema = z.object({
  username: z.string().trim().min(1, "Username is required").max(80, "Username is too long"),
  password: z.string().min(8, "The temporary password needs at least 8 characters"),
  roleIds: z.array(z.string()),
});

type CreateAdminUserValues = z.infer<typeof createAdminUserSchema>;

export function CreateAdminUserDialog({ onClose }: { onClose: () => void }) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const canAssignRoles = can("ROLE_READ") && can("ROLE_ASSIGN");

  const roles = useQuery({ queryKey: ADMIN_ROLES_KEY, queryFn: fetchAdminRoles, enabled: canAssignRoles });

  const {
    register,
    control,
    setValue,
    handleSubmit,
    formState: { errors },
  } = useForm<CreateAdminUserValues>({
    resolver: zodResolver(createAdminUserSchema),
    defaultValues: { username: "", password: generateTemporaryPassword(), roleIds: [] },
  });

  const mutation = useMutation({
    mutationFn: (values: CreateAdminUserValues) =>
      clientFetch("/api/admin-users", {
        method: "POST",
        body: { username: values.username, password: values.password, roleIds: values.roleIds },
      }),
    onSuccess: async (_result, values) => {
      toast.success(`Admin user created. Share the temporary password for ${values.username.trim()} securely.`);
      await queryClient.invalidateQueries({ queryKey: ADMIN_USERS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not create the admin user."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>New admin user</DialogTitle>
            <DialogDescription>
              They sign in with this temporary password and must choose their own on first login.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="admin-username">Username</Label>
            <Input id="admin-username" className="h-11" autoComplete="off" {...register("username")} />
            {errors.username ? <p className="text-sm text-destructive">{errors.username.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="admin-temporary-password">Temporary password</Label>
            <div className="flex gap-2">
              <Input id="admin-temporary-password" className="h-11 font-mono" autoComplete="off" {...register("password")} />
              <Button
                type="button"
                variant="outline"
                size="icon"
                className="size-11 shrink-0"
                aria-label="Generate a new temporary password"
                onClick={() => setValue("password", generateTemporaryPassword(), { shouldValidate: true })}
              >
                <RefreshCw className="size-4" />
              </Button>
            </div>
            {errors.password ? <p className="text-sm text-destructive">{errors.password.message}</p> : null}
          </div>

          {canAssignRoles ? (
            <div className="flex flex-col gap-2">
              <Label>Roles</Label>
              {roles.isLoading ? <p className="text-sm text-muted-foreground">Loading roles…</p> : null}
              <Controller
                control={control}
                name="roleIds"
                render={({ field }) => (
                  <ul className="flex max-h-40 flex-col gap-1 overflow-y-auto">
                    {(roles.data ?? []).map((role) => (
                      <li key={role.id}>
                        <label className="flex cursor-pointer items-center gap-3 rounded-md px-2 py-1.5 text-sm hover:bg-muted">
                          <input
                            type="checkbox"
                            checked={field.value.includes(role.id)}
                            onChange={(event) =>
                              field.onChange(
                                event.target.checked ? [...field.value, role.id] : field.value.filter((id) => id !== role.id),
                              )
                            }
                          />
                          {role.name}
                        </label>
                      </li>
                    ))}
                  </ul>
                )}
              />
            </div>
          ) : null}

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Create
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
