"use client";

import { useQuery } from "@tanstack/react-query";
import { Badge } from "@/components/ui/badge";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { DetailField, DetailSection, RejectionReasonNotice } from "@/components/detail/detail-parts";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import {
  CANCEL_REASON_LABELS,
  ORDER_STATUS_LABELS,
  formatDeliveryAddress,
  formatDistance,
  formatMoney,
  orderStatusVariant,
} from "@/lib/orders/presentation";
import type { AdminOrder } from "@/lib/orders/admin-order";
import { formatOrderTime } from "@/lib/orders/format-order-time";
import { ApiError } from "@/types/api-error";
import { OrderDishes } from "./order-dishes";

export function OrderDetailSheet({ orderId, onClose }: { orderId: string | null; onClose: () => void }) {
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["order", orderId],
    queryFn: () => clientFetch<AdminOrder>(`/api/orders/${orderId}`),
    enabled: orderId !== null,
  });
  const order = data?.order;

  return (
    <Sheet open={orderId !== null} onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-lg">
        <SheetHeader>
          <SheetTitle>{order?.reference ?? "Order"}</SheetTitle>
          <SheetDescription>Order details</SheetDescription>
        </SheetHeader>

        <div className="flex flex-col gap-4 px-4 pb-6">
          {isLoading ? <Skeleton className="h-40 w-full" /> : null}

          {isError ? (
            <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
          ) : null}

          {data && order ? (
            <>
              <Badge variant={orderStatusVariant(order.status)} className="w-fit">
                {ORDER_STATUS_LABELS[order.status]}
              </Badge>

              {data.cancelReason ? (
                <RejectionReasonNotice
                  title="Why it was cancelled"
                  reason={[CANCEL_REASON_LABELS[data.cancelReason] ?? data.cancelReason, order.statusReason]
                    .filter(Boolean)
                    .join(", ")}
                />
              ) : order.statusReason ? (
                <RejectionReasonNotice title="Reason given" reason={order.statusReason} />
              ) : null}

              <DetailSection title="Restaurant">
                <DetailField label="Restaurant" value={order.business.displayName} />
                <DetailField label="Location" value={order.location.name} />
              </DetailSection>

              <OrderDishes lines={order.lines} />

              <DetailSection title="Amounts">
                <DetailField label="Subtotal (paid to the restaurant)" value={formatMoney(order.subtotal)} />
                <DetailField label="Delivery fee" value={formatMoney(order.deliveryFee)} />
                <DetailField label="Commission" value={formatMoney(order.commission)} />
                <DetailField label="Total paid by the customer" value={formatMoney(order.total)} />
              </DetailSection>

              <DetailSection title="Platform earnings">
                <DetailField label="Commission, paid by the customer" value={formatMoney(order.commission)} />
                <DetailField
                  label="Driver fee, kept from the driver"
                  value={formatMoney({ amountMinorUnits: data.driverFee, currency: order.total.currency })}
                />
                <DetailField
                  label="Earned once the customer has paid"
                  value={formatMoney({
                    amountMinorUnits: order.commission.amountMinorUnits + data.driverFee,
                    currency: order.total.currency,
                  })}
                />
              </DetailSection>

              <DetailSection title="Delivery">
                <DetailField label="Recipient" value={order.delivery.recipientName} />
                <DetailField label="Phone" value={order.delivery.recipientPhone} />
                <DetailField label="Address" value={formatDeliveryAddress(order.delivery)} />
                <DetailField label="Distance" value={formatDistance(order.delivery.distanceMeters)} />
                <DetailField label="Customer note" value={order.delivery.note} />
              </DetailSection>

              <DetailSection title="Timeline">
                <DetailField label="Placed" value={formatOrderTime(order.placedAt)} />
                <DetailField label="Paid" value={formatOrderTime(order.paidAt)} />
                <DetailField label="Accepted" value={formatOrderTime(order.acceptedAt)} />
                <DetailField label="Preparing" value={formatOrderTime(order.preparingAt)} />
                <DetailField label="Ready" value={formatOrderTime(order.readyAt)} />
                <DetailField label="Delivered" value={formatOrderTime(order.deliveredAt)} />
                <DetailField label="Rejected" value={formatOrderTime(order.rejectedAt)} />
                <DetailField label="Cancelled" value={formatOrderTime(order.cancelledAt)} />
              </DetailSection>
            </>
          ) : null}
        </div>
      </SheetContent>
    </Sheet>
  );
}
