import { clientFetch } from "@/lib/api/client";
import { actionRequiresReason } from "./status";
import type { OrderAction, VendorOrder } from "./types";

export function runOrderAction(orderId: string, action: OrderAction, reason?: string): Promise<VendorOrder> {
  return clientFetch<VendorOrder>(`/api/orders/${orderId}/${action}`, {
    method: "POST",
    body: actionRequiresReason(action) ? { reason } : undefined,
  });
}
