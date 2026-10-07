import { Button } from "@/components/ui/button";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import type { MenuGroup } from "@/lib/menu/menu-group";
import type { Product } from "@/lib/menu/product";

const SHOWN_PRODUCTS = 4;

type MenuGroupCardProps = {
  group: MenuGroup;
  products: Product[];
  canUpdate: boolean;
  onProducts: (group: MenuGroup) => void;
  onEdit: (group: MenuGroup) => void;
};

export function MenuGroupCard({ group, products, canUpdate, onProducts, onEdit }: MenuGroupCardProps) {
  const inGroup = products.filter((product) => group.productIds.includes(product.id));
  const shown = inGroup.slice(0, SHOWN_PRODUCTS);
  const hidden = group.productIds.length - shown.length;
  const count = group.productIds.length;

  return (
    <li className="flex flex-col gap-4 rounded-2xl border bg-card p-4 shadow-xs">
      <div className="flex items-start gap-3">
        <span
          className="flex size-10 shrink-0 items-center justify-center rounded-xl bg-primary/10 font-display text-lg font-semibold text-primary tabular-nums"
          title="Position on your menu"
        >
          {group.displayOrder}
        </span>
        <div className="min-w-0">
          <p className="truncate font-display text-lg font-semibold">{group.name}</p>
          <p className="text-sm text-muted-foreground">{count === 1 ? "1 product" : `${count} products`}</p>
        </div>
      </div>

      {count > 0 ? (
        <div className="flex items-center -space-x-2">
          {shown.map((product) => (
            <ProductThumbnail key={product.id} url={product.images[0]?.url} className="size-10 ring-2 ring-card" />
          ))}
          {hidden > 0 ? (
            <span className="z-10 flex size-10 items-center justify-center rounded-md border bg-muted text-xs font-medium ring-2 ring-card">
              +{hidden}
            </span>
          ) : null}
        </div>
      ) : (
        <p className="rounded-lg bg-muted px-3 py-2 text-sm text-muted-foreground">No product yet. Add some so customers see this section.</p>
      )}

      {canUpdate ? (
        <div className="mt-auto flex gap-2">
          <Button size="sm" variant="outline" className="flex-1" onClick={() => onProducts(group)}>
            Products
          </Button>
          <Button size="sm" variant="outline" className="flex-1" onClick={() => onEdit(group)}>
            Edit
          </Button>
        </div>
      ) : null}
    </li>
  );
}
