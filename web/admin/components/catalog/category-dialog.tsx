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
import type { CategoryKind, ManagedCategory } from "@/lib/categories/types";
import { ApiError } from "@/types/api";

const categoryFormSchema = z.object({
  name: z.string().trim().min(1, "Name is required").max(80, "Name is too long"),
  displayOrder: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
});

type CategoryFormValues = z.infer<typeof categoryFormSchema>;

export function categoriesQueryKey(kind: CategoryKind) {
  return ["admin-categories", kind] as const;
}

export function CategoryDialog({
  kind,
  itemLabel,
  category,
  nextDisplayOrder,
  onClose,
}: {
  kind: CategoryKind;
  itemLabel: string;
  category: ManagedCategory | null;
  nextDisplayOrder: number;
  onClose: () => void;
}) {
  const queryClient = useQueryClient();
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<CategoryFormValues>({
    resolver: zodResolver(categoryFormSchema),
    defaultValues: {
      name: category?.name ?? "",
      displayOrder: String(category?.displayOrder ?? nextDisplayOrder),
    },
  });

  const mutation = useMutation({
    mutationFn: async (values: CategoryFormValues) => {
      const displayOrder = Number(values.displayOrder);
      if (!category) {
        await clientFetch("/api/admin-categories", { method: "POST", body: { kind, name: values.name, displayOrder } });
        return;
      }
      if (values.name !== category.name) {
        await clientFetch(`/api/admin-categories/${category.id}/name`, { method: "PUT", body: { name: values.name } });
      }
      if (displayOrder !== category.displayOrder) {
        await clientFetch(`/api/admin-categories/${category.id}/display-order`, { method: "PUT", body: { displayOrder } });
      }
    },
    onSuccess: async () => {
      toast.success(category ? "Saved." : "Created.");
      await queryClient.invalidateQueries({ queryKey: categoriesQueryKey(kind) });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save. Please try again."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>{category ? `Edit ${itemLabel}` : `New ${itemLabel}`}</DialogTitle>
            <DialogDescription>
              {category ? "Rename it or change where it appears in the list." : "Add it to the platform list vendors choose from."}
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="category-name">Name</Label>
            <Input id="category-name" className="h-11" {...register("name")} />
            {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="category-position">Position in list</Label>
            <Input id="category-position" className="h-11" inputMode="numeric" {...register("displayOrder")} />
            <p className="text-xs text-muted-foreground">Lower numbers appear first.</p>
            {errors.displayOrder ? <p className="text-sm text-destructive">{errors.displayOrder.message}</p> : null}
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {category ? "Save" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
