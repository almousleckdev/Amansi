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
import { clientFetch } from "@/lib/api/client";
import { MENU_GROUPS_KEY } from "@/lib/menu/queries";
import type { MenuGroup } from "@/lib/menu/menu-group";
import { ApiError } from "@/types/api-error";

const menuGroupSchema = z.object({
  name: z.string().trim().min(1, "Group name is required").max(80, "Group name is too long"),
  displayOrder: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
});

type MenuGroupFormValues = z.infer<typeof menuGroupSchema>;

export function MenuGroupDialog({
  group,
  nextDisplayOrder,
  onClose,
}: {
  group: MenuGroup | null;
  nextDisplayOrder: number;
  onClose: () => void;
}) {
  const queryClient = useQueryClient();
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<MenuGroupFormValues>({
    resolver: zodResolver(menuGroupSchema),
    defaultValues: {
      name: group?.name ?? "",
      displayOrder: String(group?.displayOrder ?? nextDisplayOrder),
    },
  });

  const mutation = useMutation({
    mutationFn: async (values: MenuGroupFormValues) => {
      const displayOrder = Number(values.displayOrder);
      if (!group) {
        await clientFetch("/api/menu/menu-groups", { method: "POST", body: { name: values.name, displayOrder } });
        return;
      }
      if (values.name !== group.name) {
        await clientFetch(`/api/menu/menu-groups/${group.id}/name`, { method: "PUT", body: { name: values.name } });
      }
      if (displayOrder !== group.displayOrder) {
        await clientFetch(`/api/menu/menu-groups/${group.id}/display-order`, { method: "PUT", body: { displayOrder } });
      }
    },
    onSuccess: async () => {
      toast.success(group ? "Menu group updated." : "Menu group created.");
      await queryClient.invalidateQueries({ queryKey: MENU_GROUPS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the menu group."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>{group ? "Edit menu group" : "New menu group"}</DialogTitle>
            <DialogDescription>
              A menu group is a section of your menu that customers browse, such as Breakfast, Lunch or Drinks. After creating
              it, add products to it.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="menu-group-name">Name</Label>
            <Input id="menu-group-name" className="h-11" placeholder="e.g. Breakfast" {...register("name")} />
            {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
          </div>

          {group ? (
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="menu-group-order">Position in menu</Label>
              <Input id="menu-group-order" className="h-11" inputMode="numeric" {...register("displayOrder")} />
              <p className="text-xs text-muted-foreground">
                Groups are shown to customers in this order. Lower numbers appear first.
              </p>
              {errors.displayOrder ? <p className="text-sm text-destructive">{errors.displayOrder.message}</p> : null}
            </div>
          ) : null}

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {group ? "Save" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
