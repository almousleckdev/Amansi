"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Textarea } from "@/components/ui/textarea";
import { ProductImagesField } from "@/components/menu/product-images-field";
import { OptionGroupsEditor } from "@/components/menu/option-groups-editor";
import { clientFetch } from "@/lib/api/client";
import { MENU_CATEGORIES_KEY, PRODUCTS_KEY, fetchMenuCategories } from "@/lib/menu/queries";
import type { Product } from "@/lib/menu/product";
import { productSchema } from "@/lib/validation/product-schema";
import { type ProductFormValues } from "@/lib/validation/product-form-values";
import { ApiError } from "@/types/api-error";

const CURRENCY = "XOF";

function jsonPut(productId: string, field: string, body: unknown) {
  return clientFetch(`/api/menu/products/${productId}/${field}`, { method: "PUT", body });
}

async function uploadImage(productId: string, image: File) {
  const formData = new FormData();
  formData.append("image", image);
  const response = await fetch(`/api/menu/products/${productId}/images`, { method: "POST", body: formData });
  if (!response.ok) {
    const problem = await response.json().catch(() => null);
    throw new ApiError(problem ?? { status: response.status, detail: "The image could not be uploaded." });
  }
}

function ProductForm({ product, onSaved }: { product: Product | null; onSaved: () => void }) {
  const queryClient = useQueryClient();
  const [newImages, setNewImages] = useState<File[]>([]);
  const [removedImageIds, setRemovedImageIds] = useState<string[]>([]);
  const [imageError, setImageError] = useState<string | null>(null);

  const categories = useQuery({ queryKey: MENU_CATEGORIES_KEY, queryFn: fetchMenuCategories });

  const {
    register,
    control,
    handleSubmit,
    formState: { errors },
  } = useForm<ProductFormValues>({
    resolver: zodResolver(productSchema),
    defaultValues: {
      name: product?.name ?? "",
      description: product?.description ?? "",
      categoryId: product?.categoryId ?? "",
      price: product ? String(product.basePrice.amountMinorUnits) : "",
    },
  });

  const mutation = useMutation({
    mutationFn: async (values: ProductFormValues) => {
      const description = values.description || null;
      const price = { amountMinorUnits: Number(values.price), currency: CURRENCY };

      if (!product) {
        const created = await clientFetch<Product>("/api/menu/products", {
          method: "POST",
          body: { categoryId: values.categoryId, name: values.name, description, basePrice: price },
        });
        for (const image of newImages) await uploadImage(created.id, image);
        return;
      }

      if (values.name !== product.name) await jsonPut(product.id, "name", { name: values.name });
      if (description !== product.description) await jsonPut(product.id, "description", { description });
      if (Number(values.price) !== product.basePrice.amountMinorUnits) await jsonPut(product.id, "price", { price });
      if (values.categoryId !== product.categoryId) await jsonPut(product.id, "category", { categoryId: values.categoryId });
      for (const imageId of removedImageIds) {
        await clientFetch(`/api/menu/products/${product.id}/images/${imageId}`, { method: "DELETE" });
      }
      for (const image of newImages) await uploadImage(product.id, image);
    },
    onSuccess: async () => {
      toast.success(product ? "Product updated." : "Product created.");
      await queryClient.invalidateQueries({ queryKey: PRODUCTS_KEY });
      onSaved();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the product."),
  });

  return (
    <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="product-name">Name</Label>
        <Input id="product-name" className="h-11" placeholder="e.g. Chicken pizza" {...register("name")} />
        {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
      </div>

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="product-description">Description</Label>
        <Textarea id="product-description" rows={3} placeholder="What is in this dish?" {...register("description")} />
        {errors.description ? <p className="text-sm text-destructive">{errors.description.message}</p> : null}
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="product-price">Price (FCFA)</Label>
          <Input id="product-price" className="h-11" inputMode="numeric" placeholder="2500" {...register("price")} />
          {errors.price ? <p className="text-sm text-destructive">{errors.price.message}</p> : null}
        </div>

        <div className="flex flex-col gap-1.5">
          <Label>Category</Label>
          <Controller
            control={control}
            name="categoryId"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger className="data-[size=default]:h-11 w-full">
                  <SelectValue placeholder={categories.isLoading ? "Loading…" : "Choose a category"} />
                </SelectTrigger>
                <SelectContent>
                  {(categories.data ?? []).map((category) => (
                    <SelectItem key={category.id} value={category.id}>
                      {category.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
          {errors.categoryId ? <p className="text-sm text-destructive">{errors.categoryId.message}</p> : null}
        </div>
      </div>

      <ProductImagesField
        existing={product?.images ?? []}
        removedIds={removedImageIds}
        newFiles={newImages}
        onRemoveExisting={(imageId) => setRemovedImageIds((ids) => [...ids, imageId])}
        onNewFilesChange={setNewImages}
        onError={setImageError}
      />
      {imageError ? <p className="text-sm text-destructive">{imageError}</p> : null}

      <Button type="submit" className="h-11" disabled={mutation.isPending}>
        {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
        {product ? "Save changes" : "Create product"}
      </Button>
    </form>
  );
}

export function ProductFormSheet({
  open,
  product,
  onClose,
}: {
  open: boolean;
  product: Product | null;
  onClose: () => void;
}) {
  return (
    <Sheet open={open} onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>{product ? product.name : "New product"}</SheetTitle>
          <SheetDescription>
            {product ? "Edit this product's details, image and options." : "Add a product to your menu."}
          </SheetDescription>
        </SheetHeader>
        {open ? (
          <div className="flex flex-col gap-6 px-4 pb-6">
            <ProductForm key={product?.id ?? "new"} product={product} onSaved={onClose} />
            {product ? <OptionGroupsEditor productId={product.id} groups={product.optionGroups} /> : null}
          </div>
        ) : null}
      </SheetContent>
    </Sheet>
  );
}
