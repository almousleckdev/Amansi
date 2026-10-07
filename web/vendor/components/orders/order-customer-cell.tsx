import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { nameInitial } from "@/lib/orders/delivery";
import type { VendorOrder } from "@/lib/orders/vendor-order";

type OrderCustomerCellProps = {
  order: VendorOrder;
};

export function OrderCustomerCell({ order }: OrderCustomerCellProps) {
  const name = order.customer?.name ?? order.delivery.recipientName ?? "Customer";
  const area = order.delivery.neighborhood ?? order.delivery.city;

  return (
    <span className="flex items-center gap-2">
      <Avatar className="size-8">
        {order.customer?.avatarUrl ? <AvatarImage src={order.customer.avatarUrl} alt={`${name} profile photo`} /> : null}
        <AvatarFallback className="text-xs">{nameInitial(name)}</AvatarFallback>
      </Avatar>
      <span className="min-w-0">
        <span className="block truncate font-medium">{name}</span>
        {area ? <span className="block truncate text-xs text-muted-foreground">{area}</span> : null}
      </span>
    </span>
  );
}
