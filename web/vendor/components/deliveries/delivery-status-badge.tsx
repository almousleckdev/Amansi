import { Badge } from "@/components/ui/badge";
import { DELIVERY_STATUS_LABELS } from "@/lib/deliveries/delivery-status-labels";
import type { DeliveryStatus } from "@/lib/deliveries/delivery-status";

function variantOf(status: DeliveryStatus) {
  if (status === "DELIVERED") return "default";
  if (status === "DISPATCH_FAILED") return "destructive";
  return "secondary";
}

export function DeliveryStatusBadge({ status }: { status: DeliveryStatus }) {
  return <Badge variant={variantOf(status)}>{DELIVERY_STATUS_LABELS[status]}</Badge>;
}
