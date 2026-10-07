"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2, RefreshCw } from "lucide-react";
import { z } from "zod";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { clientFetch } from "@/lib/api/client";
import { ADMIN_USERS_KEY } from "@/lib/administration/queries";
import { generateTemporaryPassword } from "@/lib/administration/temporary-password";
import type { AdminUserSummary } from "@/lib/administration/admin-user-summary";
import { ApiError } from "@/types/api-error";

const resetPasswordSchema = z.object({
  password: z.string().min(8, "The temporary password needs at least 8 characters"),
});

type ResetPasswordValues = z.infer<typeof resetPasswordSchema>;

export function ResetPasswordDialog({ user, onClose }: { user: AdminUserSummary; onClose: () => void }) {
  const queryClient = useQueryClient();
  const {
    register,
    setValue,
    handleSubmit,
    formState: { errors },
  } = useForm<ResetPasswordValues>({
    resolver: zodResolver(resetPasswordSchema),
    defaultValues: { password: generateTemporaryPassword() },
  });

  const mutation = useMutation({
    mutationFn: (values: ResetPasswordValues) =>
      clientFetch(`/api/admin-users/${user.id}/reset-password`, { method: "POST", body: values }),
    onSuccess: async () => {
      toast.success(`Password reset. Share the temporary password for ${user.username} securely.`);
      await queryClient.invalidateQueries({ queryKey: ADMIN_USERS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not reset the password."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>Reset password for {user.username}</DialogTitle>
            <DialogDescription>
              Their current password stops working, any lockout is cleared, and they must choose a new password on next login.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="reset-temporary-password">Temporary password</Label>
            <div className="flex gap-2">
              <Input id="reset-temporary-password" className="h-11 font-mono" autoComplete="off" {...register("password")} />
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

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Reset password
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
