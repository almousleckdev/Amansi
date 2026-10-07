"use client";

import { useMutation } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { clientFetch } from "@/lib/api/client";
import type { StaffMember } from "@/lib/restaurant/staff-member";
import { staffPasswordResetSchema } from "@/lib/validation/restaurant-schemas";
import { type StaffPasswordResetFormValues } from "@/lib/validation/staff-password-reset-form-values";
import { ApiError } from "@/types/api-error";

export function StaffPasswordResetDialog({ member, onClose }: { member: StaffMember; onClose: () => void }) {
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<StaffPasswordResetFormValues>({
    resolver: zodResolver(staffPasswordResetSchema),
    defaultValues: { password: "", confirmPassword: "" },
  });

  const mutation = useMutation({
    mutationFn: (values: StaffPasswordResetFormValues) =>
      clientFetch(`/api/restaurant/staff/${member.id}/reset-password`, { method: "POST", body: { password: values.password } }),
    onSuccess: () => {
      toast.success("Temporary password set. Share it with the staff member.");
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not reset the password."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>Reset password</DialogTitle>
            <DialogDescription>
              Set a temporary password for {member.phoneNumber}. They must choose their own password the next time they sign in.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="reset-password">Temporary password</Label>
            <Input id="reset-password" type="password" autoComplete="new-password" className="h-11" {...register("password")} />
            {errors.password ? <p className="text-sm text-destructive">{errors.password.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="reset-password-confirm">Confirm temporary password</Label>
            <Input id="reset-password-confirm" type="password" autoComplete="new-password" className="h-11" {...register("confirmPassword")} />
            {errors.confirmPassword ? <p className="text-sm text-destructive">{errors.confirmPassword.message}</p> : null}
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Set temporary password
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
