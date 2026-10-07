"use client";

import { useMutation } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { clientFetch } from "@/lib/api/client";
import { changePasswordSchema, type ChangePasswordFormValues } from "@/lib/validation/account-schemas";
import { ApiError } from "@/types/api-error";

export function ChangePasswordForm({ onChanged }: { onChanged?: () => void }) {
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<ChangePasswordFormValues>({
    resolver: zodResolver(changePasswordSchema),
    defaultValues: { currentPassword: "", newPassword: "", confirmPassword: "" },
  });

  const mutation = useMutation({
    mutationFn: (values: ChangePasswordFormValues) => clientFetch("/api/account/password", { method: "POST", body: values }),
    onSuccess: () => {
      toast.success("Password changed.");
      reset();
      onChanged?.();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not change the password."),
  });

  return (
    <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="current-password">Current password</Label>
        <Input id="current-password" type="password" autoComplete="current-password" className="h-11" {...register("currentPassword")} />
        {errors.currentPassword ? <p className="text-sm text-destructive">{errors.currentPassword.message}</p> : null}
      </div>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="new-password">New password</Label>
        <Input id="new-password" type="password" autoComplete="new-password" className="h-11" {...register("newPassword")} />
        {errors.newPassword ? <p className="text-sm text-destructive">{errors.newPassword.message}</p> : null}
      </div>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="confirm-new-password">Confirm new password</Label>
        <Input id="confirm-new-password" type="password" autoComplete="new-password" className="h-11" {...register("confirmPassword")} />
        {errors.confirmPassword ? <p className="text-sm text-destructive">{errors.confirmPassword.message}</p> : null}
      </div>

      <Button type="submit" className="h-11 self-start" disabled={mutation.isPending}>
        {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
        Change password
      </Button>
    </form>
  );
}
