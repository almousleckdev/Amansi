"use client";

import { StickyNote } from "lucide-react";
import { OrderActions } from "@/components/orders/order-actions";
import { OrderCustomerCell } from "@/components/orders/order-customer-cell";
import { OrderStatusBadge } from "@/components/orders/order-status-badge";
import { ExpediteBadge } from "@/components/orders/expedite-badge";
import { RespondBar } from "@/components/orders/respond-bar";
import { RespondCountdown } from "@/components/orders/respond-countdown";
import { TicketItems } from "@/components/orders/ticket-items";
import { useNow } from "@/hooks/use-now";
import { formatMoney } from "@/lib/menu/format";
import { availableActions } from "@/lib/orders/status";
import { formatTimeAgo } from "@/lib/orders/time";
import type { OrderStatus } from "@/lib/orders/order-status";
import type { VendorOrder } from "@/lib/orders/vendor-order";
import { cn } from "@/lib/utils";

const CLOCK_INTERVAL_MS = 30_000;

const RAIL: Record<OrderStatus, string> = {
  PLACED: "bg-primary",
  ACCEPTED: "bg-primary",
  PREPARING: "bg-primary",
  READY_FOR_PICKUP: "bg-success",
  DELIVERED: "bg-muted-foreground/40",
  REJECTED: "bg-destructive",
  CANCELLED: "bg-destructive",
};

type OrderTicketProps = {
  order: VendorOrder;
  onSelect: (order: VendorOrder) => void;
};

export function OrderTicket({ order, onSelect }: OrderTicketProps) {
  const now = useNow(CLOCK_INTERVAL_MS);
  const waitingForAnswer = order.status === "PLACED" && order.respondBy !== null;

  return (
    <article
      className={cn(
        "relative flex flex-col overflow-hidden rounded-2xl border bg-card shadow-xs transition-shadow hover:shadow-md",
        waitingForAnswer && "border-primary/40",
      )}
    >
      <span className={cn("absolute inset-y-0 left-0 w-1.5", RAIL[order.status])} aria-hidden />

      <button
        type="button"
        onClick={() => onSelect(order)}
        aria-label={`Open order ${order.reference}`}
        className="flex flex-1 flex-col gap-4 p-4 pl-5 text-left outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"
      >
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="font-mono text-sm font-medium tracking-tight">{order.reference}</p>
            <p className="text-xs text-muted-foreground">{formatTimeAgo(order.paidAt ?? order.placedAt, now)}</p>
          </div>
          <div className="flex flex-col items-end gap-1">
            <OrderStatusBadge status={order.status} />
            <ExpediteBadge order={order} />
          </div>
        </div>

        <OrderCustomerCell order={order} />

        <TicketItems lines={order.lines} />

        {order.delivery.note ? (
          <p className="flex items-start gap-2 rounded-lg bg-muted px-3 py-2 text-xs text-muted-foreground">
            <StickyNote className="mt-0.5 size-3.5 shrink-0" aria-hidden />
            <span className="line-clamp-2">{order.delivery.note}</span>
          </p>
        ) : null}

        <div className="mt-auto flex items-end justify-between gap-3 border-t border-dashed pt-3">
          <p className="text-xs text-muted-foreground">{order.location.name}</p>
          <p className="font-display text-lg font-semibold tabular-nums">{formatMoney(order.subtotal)}</p>
        </div>
      </button>

      {waitingForAnswer && order.respondBy ? (
        <div className="flex flex-col gap-2 px-4 pb-2 pl-5">
          <RespondBar startedAt={order.paidAt ?? order.placedAt} respondBy={order.respondBy} />
          <RespondCountdown respondBy={order.respondBy} />
        </div>
      ) : null}

      {availableActions(order.status).length > 0 ? (
        <div className="px-4 pb-4 pl-5">
          <OrderActions order={order} onDone={() => {}} />
        </div>
      ) : null}
    </article>
  );
}
