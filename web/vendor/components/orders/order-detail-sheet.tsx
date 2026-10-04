"use client";

import { useQuery } from "@tanstack/react-query";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { OrderActions } from "@/components/orders/order-actions";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { OrderStatusBadge } from "@/components/orders/order-status-badge";
import { formatMoney } from "@/lib/menu/format";
import { ORDERS_KEY, ORDERS_REFETCH_INTERVAL_MS, fetchOrder } from "@/lib/orders/queries";
import type { OrderDelivery, VendorOrder } from "@/lib/orders/types";
import { ApiError } from "@/types/api";

type OrderDetailSheetProps = {
  orderId: string | null;
  onClose: () => void;
};

function deliveryAddressLine(delivery: OrderDelivery): string {
  return [delivery.street, delivery.neighborhood, delivery.city, delivery.buildingDetails, delivery.landmark]
    .filter((part): part is string => Boolean(part))
    .join(", ");
}

function timestamps(order: VendorOrder): { label: string; value: string }[] {
  return [
    { label: "Placed", value: order.placedAt },
    { label: "Paid", value: order.paidAt },
    { label: "Accepted", value: order.acceptedAt },
    { label: "Preparing", value: order.preparingAt },
    { label: "Ready", value: order.readyAt },
    { label: "Rejected", value: order.rejectedAt },
    { label: "Cancelled", value: order.cancelledAt },
  ].filter((entry): entry is { label: string; value: string } => entry.value !== null);
}

export function OrderDetailSheet({ orderId, onClose }: OrderDetailSheetProps) {
  const query = useQuery({
    queryKey: [...ORDERS_KEY, orderId],
    queryFn: () => fetchOrder(orderId as string),
    enabled: orderId !== null,
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
  });

  if (orderId === null) {
    return null;
  }

  const order = query.data;

  return (
    <Sheet open={orderId !== null} onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>{order ? order.reference : "Order"}</SheetTitle>
          <SheetDescription>{order ? order.location.name : "Loading order details."}</SheetDescription>
        </SheetHeader>

        <div className="flex flex-col gap-6 px-4 pb-6">
          {query.isLoading ? (
            <div className="flex flex-col gap-2">
              <Skeleton className="h-6 w-32" />
              <Skeleton className="h-20 w-full" />
              <Skeleton className="h-20 w-full" />
            </div>
          ) : null}

          {query.isError ? (
            <ErrorState
              message={query.error instanceof ApiError ? query.error.message : undefined}
              onRetry={() => void query.refetch()}
            />
          ) : null}

          {order ? (
            <>
              <div>
                <OrderStatusBadge status={order.status} />
              </div>

              {order.statusReason ? (
                <div className="rounded-lg border bg-muted/40 p-3">
                  <p className="text-xs font-medium text-muted-foreground">Reason</p>
                  <p className="text-sm">{order.statusReason}</p>
                </div>
              ) : null}

              <div className="rounded-lg border p-3">
                <p className="text-xs font-medium text-muted-foreground">Delivery</p>
                <p className="text-sm font-medium">{order.delivery.recipientName ?? "—"}</p>
                {order.delivery.recipientPhone ? <p className="text-sm">{order.delivery.recipientPhone}</p> : null}
                <p className="text-sm text-muted-foreground">{deliveryAddressLine(order.delivery)}</p>
              </div>

              {order.delivery.note ? (
                <div className="rounded-lg border border-primary/40 bg-primary/5 p-3">
                  <p className="text-xs font-medium text-muted-foreground">Customer note</p>
                  <p className="text-sm">{order.delivery.note}</p>
                </div>
              ) : null}

              <div className="flex flex-col gap-1">
                {timestamps(order).map(({ label, value }) => (
                  <p key={label} className="text-sm text-muted-foreground">
                    {label}: {new Date(value).toLocaleString()}
                  </p>
                ))}
              </div>

              <div className="flex flex-col gap-3">
                {order.lines.map((line, index) => (
                  <div key={index} className="flex items-start gap-3 rounded-lg border p-3">
                    <ProductThumbnail url={line.imageUrl} className="size-12" />
                    <div className="flex-1">
                      <p className="text-sm font-medium">{line.productName}</p>
                      {line.options.length > 0 ? (
                        <p className="text-xs text-muted-foreground">{line.options.map((option) => option.name).join(", ")}</p>
                      ) : null}
                      <p className="text-xs text-muted-foreground">Qty {line.quantity}</p>
                    </div>
                    <p className="text-sm font-medium">{formatMoney(line.lineTotal)}</p>
                  </div>
                ))}
              </div>

              <div className="flex items-center justify-between border-t pt-3">
                <p className="text-sm font-medium">Subtotal</p>
                <p className="text-sm font-medium">{formatMoney(order.subtotal)}</p>
              </div>

              <OrderActions order={order} onDone={onClose} />
            </>
          ) : null}
        </div>
      </SheetContent>
    </Sheet>
  );
}
