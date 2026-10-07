import { Images, ShoppingBag } from "lucide-react";
import { Button } from "@/components/ui/button";
import { formatMoney } from "@/lib/menu/format";
import type { Product } from "@/lib/menu/product";
import { cn } from "@/lib/utils";

type ProductCardProps = {
  product: Product;
  categoryName: string | undefined;
  canUpdate: boolean;
  onView: (product: Product) => void;
  onEdit: (product: Product) => void;
  onToggle: (product: Product) => void;
};

export function ProductCard({ product, categoryName, canUpdate, onView, onEdit, onToggle }: ProductCardProps) {
  const available = product.status === "ACTIVE";
  const cover = product.images[0]?.url;
  const choices = product.optionGroups.length;

  return (
    <article className="flex flex-col overflow-hidden rounded-2xl border bg-card shadow-xs transition-shadow hover:shadow-md">
      <button
        type="button"
        onClick={() => onView(product)}
        aria-label={`View ${product.name}`}
        className="flex flex-1 flex-col text-left outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      >
        <span className="relative block aspect-[4/3] w-full overflow-hidden bg-muted">
          {cover ? (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={cover} alt="" className={cn("size-full object-cover", !available && "grayscale")} />
          ) : (
            <span className="flex size-full items-center justify-center text-muted-foreground">
              <ShoppingBag className="size-8" aria-hidden />
            </span>
          )}
          <span
            className={cn(
              "absolute top-3 left-3 rounded-full px-2.5 py-0.5 text-xs font-medium",
              available ? "bg-success text-success-foreground" : "bg-foreground/80 text-background",
            )}
          >
            {available ? "Available" : "Disabled"}
          </span>
          {product.images.length > 1 ? (
            <span className="absolute right-3 bottom-3 flex items-center gap-1 rounded-full bg-foreground/75 px-2 py-0.5 text-xs text-background">
              <Images className="size-3" aria-hidden />
              {product.images.length}
            </span>
          ) : null}
        </span>

        <span className={cn("flex flex-1 flex-col gap-1 p-4", !available && "opacity-70")}>
          <span className="flex items-start justify-between gap-3">
            <span className="font-medium leading-snug">{product.name}</span>
            <span className="font-display text-base font-semibold tabular-nums whitespace-nowrap">{formatMoney(product.basePrice)}</span>
          </span>
          <span className="text-xs text-muted-foreground">
            {categoryName ?? "No category"}
            {choices > 0 ? ` · ${choices === 1 ? "1 choice" : `${choices} choices`}` : ""}
          </span>
        </span>
      </button>

      {canUpdate ? (
        <div className="flex gap-2 border-t px-4 py-3">
          <Button size="sm" variant="outline" className="flex-1" onClick={() => onEdit(product)}>
            Edit
          </Button>
          <Button size="sm" variant="outline" className="flex-1" onClick={() => onToggle(product)}>
            {available ? "Disable" : "Enable"}
          </Button>
        </div>
      ) : null}
    </article>
  );
}
