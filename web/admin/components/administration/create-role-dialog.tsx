"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { z } from "zod";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { clientFetch } from "@/lib/api/client";
import { ADMIN_ROLES_KEY } from "@/lib/administration/queries";
import { ApiError } from "@/types/api-error";

const createRoleSchema = z.object({
  name: z.string().trim().min(1, "Role name is required").max(60, "Role name is too long"),
  description: z.string().trim().max(300, "Description is too long"),
});

type CreateRoleValues = z.infer<typeof createRoleSchema>;

export function CreateRoleDialog({ onCreated, onClose }: { onCreated: (roleId: string) => void; onClose: () => void }) {
  const queryClient = useQueryClient();
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<CreateRoleValues>({ resolver: zodResolver(createRoleSchema), defaultValues: { name: "", description: "" } });

  const mutation = useMutation({
    mutationFn: (values: CreateRoleValues) => clientFetch<{ id: string }>("/api/admin-roles", { method: "POST", body: values }),
    onSuccess: async (role) => {
      toast.success("Role created. Choose its permissions next.");
      await queryClient.invalidateQueries({ queryKey: ADMIN_ROLES_KEY });
      onCreated(role.id);
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not create the role."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>New role</DialogTitle>
            <DialogDescription>A role is a named set of permissions you can give to admin users.</DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="role-name">Name</Label>
            <Input id="role-name" className="h-11" placeholder="e.g. Support agent" {...register("name")} />
            {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="role-description">Description</Label>
            <Textarea id="role-description" rows={3} placeholder="What is this role for?" {...register("description")} />
            {errors.description ? <p className="text-sm text-destructive">{errors.description.message}</p> : null}
          </div>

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
