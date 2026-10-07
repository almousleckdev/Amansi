import { Zap } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import type { VendorOrder } from "@/lib/orders/vendor-order";

export function ExpediteBadge({ order }: { order: VendorOrder }) {
  if (!order.expediteRequestedAt) return null;
  return (
    <Badge variant="outline" className="gap-1 border-primary/40 text-primary">
      <Zap className="size-3" />
      Customer is in a hurry
    </Badge>
  );
}
