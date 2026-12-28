"use client";

import Link from "next/link";
import { BellRing, Volume2 } from "lucide-react";
import { useAuth } from "@/components/providers/auth-provider";
import { Button } from "@/components/ui/button";
import { allowSound, useSoundAllowed } from "@/lib/audio/use-sound-allowed";
import type { VendorOrder } from "@/lib/orders/vendor-order";
import { useNewOrderRinging } from "./use-new-order-ringing";
import { useWaitingOrders } from "./use-waiting-orders";

function titleOf(orders: VendorOrder[], total: number): string {
  if (total > 1) return `${total} new orders are waiting for your answer`;
  const name = orders[0].customer?.name;
  return name ? `New order from ${name}` : "New order";
}

export function NewOrderAlert() {
  const { can } = useAuth();
  const { items: orders, total } = useWaitingOrders(can("ORDER_READ"));
  const soundAllowed = useSoundAllowed();
  useNewOrderRinging(orders, soundAllowed);

  if (orders.length === 0) return null;

  return (
    <div role="alert" className="flex flex-wrap items-center gap-3 border-b bg-primary px-4 py-2 text-sm text-primary-foreground md:px-6">
      <BellRing className="size-4 shrink-0" aria-hidden />
      <span className="min-w-0 flex-1 truncate font-medium">{titleOf(orders, total)}</span>
      {soundAllowed ? null : (
        <Button type="button" size="sm" variant="secondary" onClick={allowSound}>
          <Volume2 /> Enable sound
        </Button>
      )}
      <Button asChild size="sm" variant="secondary">
        <Link href="/orders">Accept or reject</Link>
      </Button>
    </div>
  );
}
