"use client";

import { useState } from "react";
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
import { ImageUploadField } from "@/components/categories/image-upload-field";
import { clientFetch, clientUpload } from "@/lib/api/client";
import { logoProblem } from "@/lib/categories/logo";
import type { ProductCategory } from "@/lib/product-categories/product-category";
import { ApiError } from "@/types/api-error";

const categoryFormSchema = z.object({
  name: z.string().trim().min(1, "Name is required").max(80, "Name is too long"),
  displayOrder: z.string().trim().regex(/^\d+$/, "Enter a whole number"),
});

type CategoryFormValues = z.infer<typeof categoryFormSchema>;

export const PRODUCT_CATEGORIES_QUERY_KEY = ["admin-product-categories"] as const;

export function ProductCategoryDialog({
  category,
  nextDisplayOrder,
  onClose,
}: {
  category: ProductCategory | null;
  nextDisplayOrder: number;
  onClose: () => void;
}) {
  const queryClient = useQueryClient();
  const [logo, setLogo] = useState<File | null>(null);
  const [logoError, setLogoError] = useState<string | null>(null);
  const existingLogoUrl = category?.logoUrl ?? null;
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
        const form = new FormData();
        form.set("name", values.name);
        form.set("displayOrder", String(displayOrder));
        form.set("logo", logo as File);
        await clientUpload("/api/admin-product-categories", form);
        return;
      }
      if (logo) {
        const form = new FormData();
        form.set("logo", logo);
        await clientUpload(`/api/admin-product-categories/${category.id}/logo`, form, "PUT");
      }
      if (values.name !== category.name) {
        await clientFetch(`/api/admin-product-categories/${category.id}/name`, { method: "PUT", body: { name: values.name } });
      }
      if (displayOrder !== category.displayOrder) {
        await clientFetch(`/api/admin-product-categories/${category.id}/display-order`, { method: "PUT", body: { displayOrder } });
      }
    },
    onSuccess: async () => {
      toast.success(category ? "Saved." : "Created.");
      await queryClient.invalidateQueries({ queryKey: PRODUCT_CATEGORIES_QUERY_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save. Please try again."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form
          onSubmit={handleSubmit((values) => {
            const needsLogo = !existingLogoUrl || logo !== null;
            const problem = needsLogo ? logoProblem(logo) : null;
            setLogoError(problem);
            if (problem) return;
            mutation.mutate(values);
          })}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>{category ? "Edit product category" : "New product category"}</DialogTitle>
            <DialogDescription>
              {category ? "Change its logo, rename it, or change where it appears in the list." : "Every category needs a logo. Add it to the platform list vendors choose from."}
            </DialogDescription>
          </DialogHeader>

          <ImageUploadField
            id="category-logo"
            label="Logo"
            hint="Required. JPG, PNG or WebP, up to 5 MB. A square image works best."
            file={logo}
            existingUrl={existingLogoUrl}
            error={logoError}
            onChange={(file) => {
              setLogo(file);
              setLogoError(file ? logoProblem(file) : null);
            }}
          />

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
