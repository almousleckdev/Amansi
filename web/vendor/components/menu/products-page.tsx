"use client";

import { useMemo, useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Images, Loader2, Plus, Search, ShoppingBag } from "lucide-react";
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
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { useAuth } from "@/components/providers/auth-provider";
import { ErrorState } from "@/components/feedback/error-state";
import { ProductDetailSheet } from "@/components/menu/product-detail-sheet";
import { ProductFormSheet } from "@/components/menu/product-form-sheet";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { clientFetch } from "@/lib/api/client";
import { formatMoney } from "@/lib/menu/format";
import { MENU_CATEGORIES_KEY, PRODUCTS_KEY, fetchMenuCategories, fetchProducts } from "@/lib/menu/queries";
import type { Product } from "@/lib/menu/types";
import { ApiError } from "@/types/api";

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
    <div className="flex flex-1 flex-col gap-4">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Products</h1>
          <p className="text-sm text-muted-foreground">Manage what customers can order from your menu.</p>
        </div>
        {canUpdate ? (
          <Button onClick={() => setEditing({ kind: "new" })}>
            <Plus className="size-4" />
            New product
          </Button>
        ) : null}
      </div>

      <div className="relative w-full sm:w-72">
        <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
        <Input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search products" className="pl-8" />
      </div>

      {products.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full" />
          <Skeleton className="h-14 w-full" />
          <Skeleton className="h-14 w-full" />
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
        <div className="rounded-lg border">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Product</TableHead>
                <TableHead>Category</TableHead>
                <TableHead>Price</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {visible.map((product) => (
                <TableRow key={product.id} className="cursor-pointer" onClick={() => setViewingId(product.id)}>
                  <TableCell>
                    <div className="flex items-center gap-3">
                      <div className="relative">
                        <ProductThumbnail url={product.images[0]?.url} />
                        {product.images.length > 1 ? (
                          <span className="absolute -right-1.5 -bottom-1.5 flex items-center gap-0.5 rounded-full bg-primary px-1.5 text-[10px] font-medium text-primary-foreground">
                            <Images className="size-2.5" />
                            {product.images.length}
                          </span>
                        ) : null}
                      </div>
                      <div>
                        <div className="font-medium">{product.name}</div>
                        {product.optionGroups.length > 0 ? (
                          <div className="text-xs text-muted-foreground">
                            {product.optionGroups.length === 1 ? "1 choice" : `${product.optionGroups.length} choices`}
                          </div>
                        ) : null}
                      </div>
                    </div>
                  </TableCell>
                  <TableCell className="text-muted-foreground">{categoryNames.get(product.categoryId) ?? "—"}</TableCell>
                  <TableCell>{formatMoney(product.basePrice)}</TableCell>
                  <TableCell>
                    <Badge variant={product.status === "ACTIVE" ? "default" : "secondary"}>
                      {product.status === "ACTIVE" ? "Available" : "Disabled"}
                    </Badge>
                  </TableCell>
                  <TableCell onClick={(event) => event.stopPropagation()}>
                    <div className="flex justify-end gap-2">
                      <Button size="sm" variant="outline" onClick={() => setViewingId(product.id)}>
                        View
                      </Button>
                      {canUpdate ? (
                        <>
                          <Button size="sm" variant="outline" onClick={() => setEditing({ kind: "edit", productId: product.id })}>
                            Edit
                          </Button>
                          <Button size="sm" variant="outline" onClick={() => setToggling(product)}>
                            {product.status === "ACTIVE" ? "Disable" : "Enable"}
                          </Button>
                        </>
                      ) : null}
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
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
