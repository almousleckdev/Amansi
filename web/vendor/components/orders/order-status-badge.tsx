import { Badge } from "@/components/ui/badge";
import { ORDER_STATUS_LABELS, orderStatusVariant } from "@/lib/orders/status";
import type { OrderStatus } from "@/lib/orders/order-status";

export function OrderStatusBadge({ status }: { status: OrderStatus }) {
  return <Badge variant={orderStatusVariant(status)}>{ORDER_STATUS_LABELS[status]}</Badge>;
}
