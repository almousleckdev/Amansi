"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { clientFetch } from "@/lib/api/client";
import { MENU_GROUPS_KEY, PRODUCTS_KEY, fetchProducts } from "@/lib/menu/queries";
import type { MenuGroup } from "@/lib/menu/menu-group";
import { ApiError } from "@/types/api-error";

export function MenuGroupProductsDialog({ group, onClose }: { group: MenuGroup; onClose: () => void }) {
  const queryClient = useQueryClient();
  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts });

  const mutation = useMutation({
    mutationFn: ({ productId, include }: { productId: string; include: boolean }) =>
      clientFetch(`/api/menu/menu-groups/${group.id}/products/${productId}`, { method: include ? "POST" : "DELETE" }),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: MENU_GROUPS_KEY }),
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not update the menu group."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Products in {group.name}</DialogTitle>
          <DialogDescription>Choose which products appear in this menu group.</DialogDescription>
        </DialogHeader>

        {products.isLoading ? <Skeleton className="h-32 w-full" /> : null}

        {products.data && products.data.length === 0 ? (
          <p className="text-sm text-muted-foreground">Create a product first, then add it to a group.</p>
        ) : null}

        <ul className="flex max-h-80 flex-col gap-1 overflow-y-auto">
          {(products.data ?? []).map((product) => (
            <li key={product.id}>
              <label className="flex cursor-pointer items-center gap-3 rounded-md px-2 py-2 text-sm hover:bg-muted">
                <input
                  type="checkbox"
                  checked={group.productIds.includes(product.id)}
                  disabled={mutation.isPending}
                  onChange={(event) => mutation.mutate({ productId: product.id, include: event.target.checked })}
                />
                {product.name}
              </label>
            </li>
          ))}
        </ul>

        <DialogFooter>
          <Button onClick={onClose}>Done</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
