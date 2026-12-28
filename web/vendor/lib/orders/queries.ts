import { clientFetch } from "@/lib/api/client";
import type { OrderCounts } from "./order-counts";
import type { OrderPage } from "./order-page";
import type { OrderSort } from "./order-sort";
import type { OrderStatus } from "./order-status";
import type { VendorOrder } from "./vendor-order";

export const ORDERS_KEY = ["orders"] as const;
export const ORDER_COUNTS_KEY = ["orders", "counts"] as const;
export const ORDERS_REFETCH_INTERVAL_MS = 20_000;
export const WAITING_ORDERS_KEY = ["orders", "waiting-for-answer"] as const;
export const WAITING_ORDERS_REFETCH_INTERVAL_MS = 5_000;

export type OrdersQuery = { statuses: OrderStatus[]; sort: OrderSort; page: number; size: number };

export function buildOrdersPath({ statuses, sort, page, size }: OrdersQuery): string {
  const params = new URLSearchParams();
  if (statuses.length > 0) {
    params.set("status", statuses.join(","));
  }
  params.set("sort", sort);
  params.set("page", String(page));
  params.set("size", String(size));
  return `/api/orders?${params.toString()}`;
}

export const fetchOrders = (query: OrdersQuery) => clientFetch<OrderPage>(buildOrdersPath(query));
export const fetchOrderCounts = () => clientFetch<OrderCounts>("/api/orders/counts");
export const fetchOrder = (orderId: string) => clientFetch<VendorOrder>(`/api/orders/${orderId}`);
