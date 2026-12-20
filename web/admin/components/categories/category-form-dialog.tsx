"use client";

import { useMemo, useState } from "react";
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
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { clientFetch, clientUpload } from "@/lib/api/client";
import type { BusinessType } from "@/lib/categories/business-type";
import type { CategoryNode } from "@/lib/categories/category-node";
import { imageProblem } from "@/lib/categories/image-problem";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import { sameSelection } from "@/lib/categories/same-selection";
import { parentOptions } from "@/lib/categories/parent-options";
import { ApiError } from "@/types/api-error";
import { CATEGORIES_QUERY_KEY } from "./category-query-key";
import { BusinessTypeSelector } from "./business-type-selector";
import { ImageUploadField } from "./image-upload-field";

const TOP_LEVEL = "__top_level__";

const categoryFormSchema = z.object({
  name: z.string().trim().min(1, "Name is required").max(80, "Name is too long"),
  description: z.string().trim().max(500, "The description is too long"),
});

type CategoryFormValues = z.infer<typeof categoryFormSchema>;

type CategoryFormDialogProps = {
  category: ManagedCategory | null;
  initialParentId: string | null;
  tree: CategoryNode[];
  onClose: () => void;
};

export function CategoryFormDialog({ category, initialParentId, tree, onClose }: CategoryFormDialogProps) {
  const queryClient = useQueryClient();
  const [parentId, setParentId] = useState<string>(category ? (category.parentId ?? TOP_LEVEL) : (initialParentId ?? TOP_LEVEL));
  const [icon, setIcon] = useState<File | null>(null);
  const [image, setImage] = useState<File | null>(null);
  const [businessTypes, setBusinessTypes] = useState<BusinessType[]>(category?.businessTypes ?? []);
  const [removeImage, setRemoveImage] = useState(false);
  const [iconError, setIconError] = useState<string | null>(null);
  const [imageError, setImageError] = useState<string | null>(null);

  const options = useMemo(
    () => parentOptions(tree, category?.id ?? null, category?.parentId ?? null),
    [tree, category?.id, category?.parentId],
  );

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<CategoryFormValues>({
    resolver: zodResolver(categoryFormSchema),
    defaultValues: { name: category?.name ?? "", description: category?.description ?? "" },
  });

  const saveBusinessTypes = (categoryId: string) =>
    clientFetch(`/api/admin-categories/${categoryId}/business-types`, { method: "PUT", body: { businessTypes } });

  const mutation = useMutation({
    mutationFn: async (values: CategoryFormValues) => {
      const resolvedParent = parentId === TOP_LEVEL ? null : parentId;
      if (!category) {
        const form = new FormData();
        form.set("name", values.name);
        if (values.description) form.set("description", values.description);
        if (resolvedParent) form.set("parentId", resolvedParent);
        if (icon) form.set("icon", icon);
        if (image) form.set("image", image);
        const created = await clientUpload<{ id: string }>("/api/admin-categories", form);
        if (businessTypes.length > 0) await saveBusinessTypes(created.id);
        return;
      }
      await clientFetch(`/api/admin-categories/${category.id}`, {
        method: "PUT",
        body: { name: values.name, description: values.description || null, parentId: resolvedParent },
      });
      if (icon) {
        const form = new FormData();
        form.set("icon", icon);
        await clientUpload(`/api/admin-categories/${category.id}/icon`, form, "PUT");
      }
      if (!sameSelection(businessTypes, category.businessTypes)) await saveBusinessTypes(category.id);
      if (image) {
        const form = new FormData();
        form.set("image", image);
        await clientUpload(`/api/admin-categories/${category.id}/image`, form, "PUT");
      } else if (removeImage) {
        await clientFetch(`/api/admin-categories/${category.id}/image`, { method: "DELETE" });
      }
    },
    onSuccess: async () => {
      toast.success(category ? "Saved." : "Created.");
      await queryClient.invalidateQueries({ queryKey: CATEGORIES_QUERY_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save. Please try again."),
  });

  function chooseIcon(file: File | null) {
    setIcon(file);
    setIconError(file ? imageProblem(file, "icon") : null);
  }

  function chooseImage(file: File | null) {
    setImage(file);
    setRemoveImage(false);
    setImageError(file ? imageProblem(file, "image") : null);
  }

  const title = category ? "Edit category" : initialParentId ? "New subcategory" : "New category";

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent className="max-h-[90vh] overflow-y-auto">
        <form
          onSubmit={handleSubmit((values) => {
            if (iconError || imageError) return;
            mutation.mutate(values);
          })}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>{title}</DialogTitle>
            <DialogDescription>
              Categories are how Naddina classifies and surfaces businesses. Vendors can only pick from this list.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="category-name">Name</Label>
            <Input id="category-name" className="h-11" {...register("name")} />
            {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="category-description">Description</Label>
            <Textarea id="category-description" rows={3} {...register("description")} />
            {errors.description ? <p className="text-sm text-destructive">{errors.description.message}</p> : null}
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="category-parent">Parent category</Label>
            <Select value={parentId} onValueChange={setParentId}>
              <SelectTrigger id="category-parent" className="h-11 w-full">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value={TOP_LEVEL}>None (top-level category)</SelectItem>
                {options.map((option) => (
                  <SelectItem key={option.id} value={option.id}>
                    {option.label}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>

          <BusinessTypeSelector selected={businessTypes} onChange={setBusinessTypes} />

          <ImageUploadField
            id="category-icon"
            label="Icon"
            hint="Optional. JPG, PNG or WebP, up to 5 MB. Shown next to the category name."
            file={icon}
            existingUrl={category?.iconUrl ?? null}
            error={iconError}
            onChange={chooseIcon}
          />

          <ImageUploadField
            id="category-image"
            label="Image"
            hint="Optional. A wider picture used for banners and tiles."
            file={image}
            existingUrl={removeImage ? null : (category?.imageUrl ?? null)}
            error={imageError}
            onChange={chooseImage}
            onRemoveExisting={() => setRemoveImage(true)}
          />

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
