"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { PhoneNumberField } from "@/components/forms/phone-number-field";
import { clientFetch } from "@/lib/api/client";
import { STAFF_KEY } from "@/lib/restaurant/queries";
import { staffInviteSchema } from "@/lib/validation/restaurant-schemas";
import { type StaffInviteFormValues } from "@/lib/validation/staff-invite-form-values";
import { ApiError } from "@/types/api-error";

export const ROLE_LABELS = { OWNER: "Owner", MANAGER: "Manager", STAFF: "Staff" } as const;

export function StaffInviteDialog({ canInviteManagers, onClose }: { canInviteManagers: boolean; onClose: () => void }) {
  const queryClient = useQueryClient();
  const {
    register,
    control,
    handleSubmit,
    formState: { errors },
  } = useForm<StaffInviteFormValues>({
    resolver: zodResolver(staffInviteSchema),
    defaultValues: { phoneNumber: "", password: "", confirmPassword: "", role: "STAFF" },
  });

  const mutation = useMutation({
    mutationFn: (values: StaffInviteFormValues) =>
      clientFetch("/api/restaurant/staff", {
        method: "POST",
        body: { phoneNumber: values.phoneNumber, password: values.password, role: values.role, locationScope: { type: "ALL" } },
      }),
    onSuccess: async () => {
      toast.success("Staff member added. They can sign in with their phone number and the temporary password.");
      await queryClient.invalidateQueries({ queryKey: STAFF_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not add the staff member."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>Add a staff member</DialogTitle>
            <DialogDescription>
              They sign in with this phone number and the temporary password you set, and are asked to choose their own
              password the first time. The role controls what they can do.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="staff-phone">Phone number</Label>
            <Controller
              control={control}
              name="phoneNumber"
              render={({ field }) => (
                <PhoneNumberField
                  id="staff-phone"
                  value={field.value}
                  onChange={field.onChange}
                  onBlur={field.onBlur}
                  ariaInvalid={Boolean(errors.phoneNumber)}
                />
              )}
            />
            {errors.phoneNumber ? <p className="text-sm text-destructive">{errors.phoneNumber.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="staff-password">Temporary password</Label>
            <Input id="staff-password" type="password" autoComplete="new-password" className="h-11" {...register("password")} />
            {errors.password ? <p className="text-sm text-destructive">{errors.password.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="staff-password-confirm">Confirm temporary password</Label>
            <Input id="staff-password-confirm" type="password" autoComplete="new-password" className="h-11" {...register("confirmPassword")} />
            {errors.confirmPassword ? <p className="text-sm text-destructive">{errors.confirmPassword.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label>Role</Label>
            <Controller
              control={control}
              name="role"
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger className="data-[size=default]:h-11 w-full">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="STAFF">Staff · view menu, handle orders</SelectItem>
                    {canInviteManagers ? <SelectItem value="MANAGER">Manager · manage menu, locations and staff</SelectItem> : null}
                  </SelectContent>
                </Select>
              )}
            />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Add staff member
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
