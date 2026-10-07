"use client";

import { StickyNote } from "lucide-react";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { OrderCustomerCell } from "@/components/orders/order-customer-cell";
import { ExpediteBadge } from "@/components/orders/expedite-badge";
import { OrderStatusBadge } from "@/components/orders/order-status-badge";
import { RespondCountdown } from "@/components/orders/respond-countdown";
import { useNow } from "@/hooks/use-now";
import { formatMoney } from "@/lib/menu/format";
import { formatTimeAgo } from "@/lib/orders/time";
import type { VendorOrder } from "@/lib/orders/vendor-order";
import { cn } from "@/lib/utils";

const THUMBNAILS = 3;
const CLOCK_INTERVAL_MS = 30_000;

function itemsSummary(order: VendorOrder): string {
  const totalQuantity = order.lines.reduce((sum, line) => sum + line.quantity, 0);
  const firstProductName = order.lines[0]?.productName ?? "";
  const unit = totalQuantity === 1 ? "item" : "items";
  return `${totalQuantity} ${unit} · ${firstProductName}`;
}

function ThumbnailStack({ order }: { order: VendorOrder }) {
  const shown = order.lines.slice(0, THUMBNAILS);
  const hidden = order.lines.length - shown.length;
  return (
    <span className="flex shrink-0 items-center -space-x-2">
      {shown.map((line, index) => (
        <ProductThumbnail key={index} url={line.imageUrl} className="size-8 ring-2 ring-card" />
      ))}
      {hidden > 0 ? (
        <span className="z-10 flex size-8 items-center justify-center rounded-md border bg-muted text-xs font-medium ring-2 ring-card">
          +{hidden}
        </span>
      ) : null}
    </span>
  );
}

type OrderListProps = {
  orders: VendorOrder[];
  onSelect: (order: VendorOrder) => void;
};

export function OrderList({ orders, onSelect }: OrderListProps) {
  const now = useNow(CLOCK_INTERVAL_MS);

  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead>Reference</TableHead>
            <TableHead>Customer</TableHead>
            <TableHead>Location</TableHead>
            <TableHead>Items</TableHead>
            <TableHead>Subtotal</TableHead>
            <TableHead>Status</TableHead>
            <TableHead>Respond by</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {orders.map((order) => (
            <TableRow
              key={order.id}
              className={cn("cursor-pointer", order.status === "PLACED" && "bg-primary/5 hover:bg-primary/10")}
              onClick={() => onSelect(order)}
            >
              <TableCell>
                <span className="block font-medium">{order.reference}</span>
                <span className="block text-xs text-muted-foreground">{formatTimeAgo(order.paidAt ?? order.placedAt, now)}</span>
              </TableCell>
              <TableCell>
                <OrderCustomerCell order={order} />
              </TableCell>
              <TableCell>{order.location.name}</TableCell>
              <TableCell>
                <span className="flex items-center gap-3">
                  <ThumbnailStack order={order} />
                  <span className="min-w-0 text-muted-foreground">{itemsSummary(order)}</span>
                  {order.delivery.note ? (
                    <StickyNote className="size-4 shrink-0 text-viz-2" aria-label="The customer left a note" />
                  ) : null}
                </span>
              </TableCell>
              <TableCell className="font-medium tabular-nums">{formatMoney(order.subtotal)}</TableCell>
              <TableCell>
                <OrderStatusBadge status={order.status} />
                <ExpediteBadge order={order} />
              </TableCell>
              <TableCell>
                {order.status === "PLACED" && order.respondBy ? <RespondCountdown respondBy={order.respondBy} /> : null}
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
