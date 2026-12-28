import { useEffect } from "react";
import { useQuery } from "@tanstack/react-query";
import { everyInBackground } from "@/lib/browser/every-in-background";
import type { OrderPage } from "@/lib/orders/order-page";
import { fetchOrders, WAITING_ORDERS_KEY, WAITING_ORDERS_REFETCH_INTERVAL_MS } from "@/lib/orders/queries";

const MOST_ANNOUNCED = 10;
const NONE: Pick<OrderPage, "items" | "total"> = { items: [], total: 0 };

export function useWaitingOrders(enabled: boolean): Pick<OrderPage, "items" | "total"> {
  const { data, refetch } = useQuery({
    queryKey: WAITING_ORDERS_KEY,
    queryFn: () => fetchOrders({ statuses: ["PLACED"], sort: "oldest", page: 0, size: MOST_ANNOUNCED }),
    enabled,
  });

  useEffect(() => {
    if (!enabled) return;
    return everyInBackground(WAITING_ORDERS_REFETCH_INTERVAL_MS, () => void refetch({ cancelRefetch: false }));
  }, [enabled, refetch]);

  return enabled ? (data ?? NONE) : NONE;
}
