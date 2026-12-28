import { useEffect, useRef } from "react";
import { runInOneTab } from "@/lib/browser/run-in-one-tab";
import { announceNewOrders } from "@/lib/orders/announce-new-orders";
import type { VendorOrder } from "@/lib/orders/vendor-order";

const RINGING_TAB = "naddina-new-order-ringing";

export function useNewOrderRinging(orders: VendorOrder[], soundAllowed: boolean): void {
  const waiting = useRef(orders);
  const rings = soundAllowed && orders.length > 0;

  useEffect(() => {
    waiting.current = orders;
  }, [orders]);

  useEffect(() => {
    if (!rings) return;
    const stop = new AbortController();
    void runInOneTab(RINGING_TAB, stop.signal, () => announceNewOrders(() => waiting.current, stop.signal));
    return () => stop.abort();
  }, [rings]);
}
