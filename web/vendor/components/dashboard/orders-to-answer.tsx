"use client";

import { CheckCircle2 } from "lucide-react";
import { ChartCard } from "@/components/analytics/chart-card";
import { Skeleton } from "@/components/ui/skeleton";
import { RespondCountdown } from "@/components/orders/respond-countdown";
import { formatFranc, formatNumber } from "@/lib/analytics/format";
import type { VendorOrder } from "@/lib/orders/vendor-order";

type OrdersToAnswerProps = {
  orders: VendorOrder[] | undefined;
  loading: boolean;
  onSelect: (orderId: string) => void;
};

function itemCount(order: VendorOrder): number {
  return order.lines.reduce((sum, line) => sum + line.quantity, 0);
}

export function OrdersToAnswer({ orders, loading, onSelect }: OrdersToAnswerProps) {
  return (
    <ChartCard title="Orders to answer" description="Paid orders waiting for you to accept or reject." className="lg:col-span-4">
      {loading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-14 w-full" />
          <Skeleton className="h-14 w-full" />
        </div>
      ) : null}

      {orders && orders.length === 0 ? (
        <div className="flex flex-col items-center gap-2 py-8 text-center">
          <CheckCircle2 className="size-7 text-success" aria-hidden />
          <p className="text-sm font-medium">Nothing is waiting</p>
          <p className="text-sm text-muted-foreground">New paid orders show up here the moment they arrive.</p>
        </div>
      ) : null}

      {orders && orders.length > 0 ? (
        <ul className="flex flex-col gap-2">
          {orders.map((order) => (
            <li key={order.id}>
              <button
                type="button"
                onClick={() => onSelect(order.id)}
                className="flex w-full flex-col gap-1 rounded-xl border p-3 text-left transition-colors hover:bg-muted focus-visible:ring-2 focus-visible:ring-ring focus-visible:outline-none"
              >
                <span className="flex items-baseline justify-between gap-3">
                  <span className="font-medium">{order.reference}</span>
                  <span className="text-sm tabular-nums">{formatFranc(order.subtotal.amountMinorUnits)}</span>
                </span>
                <span className="flex items-baseline justify-between gap-3 text-xs text-muted-foreground">
                  <span>
                    {formatNumber(itemCount(order))} {itemCount(order) === 1 ? "item" : "items"} · {order.location.name}
                  </span>
                  {order.respondBy ? <RespondCountdown respondBy={order.respondBy} /> : null}
                </span>
              </button>
            </li>
          ))}
        </ul>
      ) : null}
    </ChartCard>
  );
}
