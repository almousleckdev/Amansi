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
import { changePasswordSchema } from "@/lib/validation/account-schemas";
import { type ChangePasswordFormValues } from "@/lib/validation/change-password-form-values";
import { ApiError } from "@/types/api-error";

const FIELDS = [
  { name: "currentPassword", label: "Current password", autoComplete: "current-password" },
  { name: "newPassword", label: "New password", autoComplete: "new-password" },
  { name: "confirmPassword", label: "Confirm new password", autoComplete: "new-password" },
] as const;

export function ChangePasswordForm() {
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
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not change the password."),
  });

  return (
    <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex max-w-md flex-col gap-4">
      {FIELDS.map((field) => (
        <div key={field.name} className="flex flex-col gap-1.5">
          <Label htmlFor={`account-${field.name}`}>{field.label}</Label>
          <Input
            id={`account-${field.name}`}
            type="password"
            autoComplete={field.autoComplete}
            className="h-11"
            aria-invalid={Boolean(errors[field.name])}
            {...register(field.name)}
          />
          {errors[field.name] ? <p className="text-sm text-destructive">{errors[field.name]?.message}</p> : null}
        </div>
      ))}
      <Button type="submit" className="h-11 self-start" disabled={mutation.isPending}>
        {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
        Change password
      </Button>
    </form>
  );
}
