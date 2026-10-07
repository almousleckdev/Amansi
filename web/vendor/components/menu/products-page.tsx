"use client";

import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2, Plus, Search, ShoppingBag } from "lucide-react";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { PageHeader } from "@/components/layout/page-header";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import { ErrorState } from "@/components/feedback/error-state";
import { ProductDetailSheet } from "@/components/menu/product-detail-sheet";
import { ProductFormSheet } from "@/components/menu/product-form-sheet";
import { ProductCard } from "@/components/menu/product-card";
import { clientFetch } from "@/lib/api/client";
import { MENU_CATEGORIES_KEY, PRODUCTS_KEY, fetchMenuCategories, fetchProducts } from "@/lib/menu/queries";
import type { Product } from "@/lib/menu/product";
import { ApiError } from "@/types/api-error";

type Editing = { kind: "closed" } | { kind: "new" } | { kind: "edit"; productId: string };

export function ProductsPage() {
  const queryClient = useQueryClient();
  const canUpdate = useAuth().can("MENU_UPDATE");
  const [search, setSearch] = useState("");
  const [editing, setEditing] = useState<Editing>({ kind: "closed" });
  const [toggling, setToggling] = useState<Product | null>(null);
  const [viewingId, setViewingId] = useState<string | null>(null);

  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts });
  const categories = useQuery({ queryKey: MENU_CATEGORIES_KEY, queryFn: fetchMenuCategories });

  const categoryNames = useMemo(
    () => new Map((categories.data ?? []).map((category) => [category.id, category.name])),
    [categories.data],
  );

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return (products.data ?? []).filter((product) => term === "" || product.name.toLowerCase().includes(term));
  }, [products.data, search]);

  const viewedProduct = (products.data ?? []).find((product) => product.id === viewingId) ?? null;

  const editedProduct =
    editing.kind === "edit" ? (products.data ?? []).find((product) => product.id === editing.productId) ?? null : null;

  const toggleMutation = useMutation({
    mutationFn: (product: Product) =>
      clientFetch(`/api/menu/products/${product.id}/${product.status === "ACTIVE" ? "deactivate" : "activate"}`, {
        method: "POST",
      }),
    onSuccess: async () => {
      toast.success("Product updated.");
      await queryClient.invalidateQueries({ queryKey: PRODUCTS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the product."),
    onSettled: () => setToggling(null),
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Products"
        description="Manage what customers can order from your menu."
        actions={canUpdate ? (
          <Button onClick={() => setEditing({ kind: "new" })}>
            <Plus className="size-4" />
            New product
          </Button>
        ) : null}
      />

      <div className="relative w-full sm:w-72">
        <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
        <Input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search products" className="pl-8" />
      </div>

      {products.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
          <Skeleton className="h-14 w-full rounded-xl" />
        </div>
      ) : null}

      {products.isError ? (
        <ErrorState
          message={products.error instanceof ApiError ? products.error.message : undefined}
          onRetry={() => void products.refetch()}
        />
      ) : null}

      {products.data && products.data.length === 0 ? (
        <EmptyState icon={ShoppingBag} title="No products" description="Create your first menu product." />
      ) : null}

      {products.data && products.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Search} title="No products found" description="Nothing matches your search." />
      ) : null}

      {visible.length > 0 ? (
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3 2xl:grid-cols-4">
          {visible.map((product) => (
            <ProductCard
              key={product.id}
              product={product}
              categoryName={categoryNames.get(product.categoryId)}
              canUpdate={canUpdate}
              onView={(chosen) => setViewingId(chosen.id)}
              onEdit={(chosen) => setEditing({ kind: "edit", productId: chosen.id })}
              onToggle={setToggling}
            />
          ))}
        </div>
      ) : null}

      <ProductDetailSheet
        product={viewedProduct}
        categoryName={viewedProduct ? categoryNames.get(viewedProduct.categoryId) : undefined}
        canEdit={canUpdate}
        onEdit={(product) => {
          setViewingId(null);
          setEditing({ kind: "edit", productId: product.id });
        }}
        onClose={() => setViewingId(null)}
      />

      <ProductFormSheet
        open={editing.kind === "new" || (editing.kind === "edit" && editedProduct !== null)}
        product={editedProduct}
        onClose={() => setEditing({ kind: "closed" })}
      />

      <AlertDialog open={toggling !== null} onOpenChange={(open) => !open && setToggling(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{toggling?.status === "ACTIVE" ? "Disable this product?" : "Enable this product?"}</AlertDialogTitle>
            <AlertDialogDescription>
              {toggling?.status === "ACTIVE"
                ? "Customers will no longer be able to order it."
                : "Customers will be able to order it again."}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={toggleMutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={toggleMutation.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (toggling) toggleMutation.mutate(toggling);
              }}
            >
              {toggleMutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {toggling?.status === "ACTIVE" ? "Disable" : "Enable"}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
