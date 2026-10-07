"use client";

import { Pencil } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { OptionGroupSummary } from "@/components/menu/option-group-summary";
import { ProductGallery } from "@/components/menu/product-gallery";
import { formatMoney } from "@/lib/menu/format";
import type { Product } from "@/lib/menu/product";

type ProductDetailSheetProps = {
  product: Product | null;
  categoryName: string | undefined;
  canEdit: boolean;
  onEdit: (product: Product) => void;
  onClose: () => void;
};

export function ProductDetailSheet({ product, categoryName, canEdit, onEdit, onClose }: ProductDetailSheetProps) {
  if (product === null) {
    return null;
  }

  return (
    <Sheet open onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>{product.name}</SheetTitle>
          <SheetDescription>{categoryName ?? "No category"}</SheetDescription>
        </SheetHeader>

        <div className="flex flex-col gap-6 px-4 pb-6">
          <ProductGallery key={product.id} images={product.images} productName={product.name} />

          <div className="flex items-center justify-between">
            <p className="text-2xl font-semibold">{formatMoney(product.basePrice)}</p>
            <Badge variant={product.status === "ACTIVE" ? "default" : "secondary"}>
              {product.status === "ACTIVE" ? "Available" : "Disabled"}
            </Badge>
          </div>

          {product.description ? (
            <div>
              <p className="text-xs font-medium text-muted-foreground">Description</p>
              <p className="text-sm">{product.description}</p>
            </div>
          ) : null}

          <div className="flex flex-col gap-3">
            <p className="text-xs font-medium text-muted-foreground">Choices for this product</p>
            {product.optionGroups.length === 0 ? (
              <p className="text-sm text-muted-foreground">No choices. Customers order it as it is.</p>
            ) : (
              product.optionGroups.map((group) => <OptionGroupSummary key={group.id} group={group} />)
            )}
          </div>

          {canEdit ? (
            <Button variant="outline" className="self-start" onClick={() => onEdit(product)}>
              <Pencil className="size-4" />
              Edit product
            </Button>
          ) : null}
        </div>
      </SheetContent>
    </Sheet>
  );
}
