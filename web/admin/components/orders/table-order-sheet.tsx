import { Badge } from "@/components/ui/badge";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { DetailField, DetailSection, RejectionReasonNotice } from "@/components/detail/detail-parts";
import type { AdminTableOrder } from "@/lib/orders/admin-table-order";
import { formatOrderTime } from "@/lib/orders/format-order-time";
import { CANCEL_REASON_LABELS, formatMoney } from "@/lib/orders/presentation";
import { tableOrderStatusLabel, tableOrderStatusVariant, tablePaymentLabel } from "@/lib/orders/table-presentation";
import { OrderDishes } from "./order-dishes";

export function TableOrderSheet({ found, onClose }: { found: AdminTableOrder | null; onClose: () => void }) {
  const order = found?.order;
  const reason = order
    ? [order.cancelReason ? (CANCEL_REASON_LABELS[order.cancelReason] ?? order.cancelReason) : null, order.statusReason]
        .filter(Boolean)
        .join(", ")
    : "";

  return (
    <Sheet open={found !== null} onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-lg">
        <SheetHeader>
          <SheetTitle>{order?.reference ?? "Order"}</SheetTitle>
          <SheetDescription>Order at the table</SheetDescription>
        </SheetHeader>

        {found && order ? (
          <div className="flex flex-col gap-4 px-4 pb-6">
            <Badge variant={tableOrderStatusVariant(order.status)} className="w-fit">
              {tableOrderStatusLabel(order.status)}
            </Badge>

            {reason ? <RejectionReasonNotice title="Reason given" reason={reason} /> : null}

            <DetailSection title="Restaurant">
              <DetailField label="Restaurant" value={found.businessName} />
              <DetailField label="Location" value={found.locationName} />
              <DetailField label="Table" value={String(found.tableNumber)} />
            </DetailSection>

            <OrderDishes lines={order.lines} />

            <DetailSection title="Payment">
              <DetailField label="Means of payment" value={tablePaymentLabel(order)} />
              <DetailField label="Total" value={formatMoney(order.total)} />
            </DetailSection>

            <DetailSection title="Timeline">
              <DetailField label="Placed" value={formatOrderTime(order.placedAt)} />
              <DetailField label="Paid" value={formatOrderTime(order.paidAt)} />
              <DetailField label="Accepted" value={formatOrderTime(order.acceptedAt)} />
              <DetailField label="Preparing" value={formatOrderTime(order.preparingAt)} />
              <DetailField label="Served" value={formatOrderTime(order.servedAt)} />
            </DetailSection>
          </div>
        ) : null}
      </SheetContent>
    </Sheet>
  );
}
