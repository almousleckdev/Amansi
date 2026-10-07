import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import type { VendorBooking } from "@/lib/bookings/vendor-booking";

const VISIBLE_DISHES = 3;

export function BookingDishes({ items }: { items: VendorBooking["items"] }) {
  if (items.length === 0) {
    return <span className="text-muted-foreground">—</span>;
  }
  const hidden = items.length - VISIBLE_DISHES;
  return (
    <div className="flex items-center -space-x-2">
      {items.slice(0, VISIBLE_DISHES).map((item, index) => (
        <ProductThumbnail key={index} url={item.imageUrl} className="size-8 border-2 border-card" />
      ))}
      {hidden > 0 ? (
        <span className="flex size-8 items-center justify-center rounded-md border-2 border-card bg-muted text-xs font-medium">
          +{hidden}
        </span>
      ) : null}
    </div>
  );
}
