import { clientFetch } from "@/lib/api/client";
import { actionRequiresReason } from "./status";
import type { OrderAction } from "./order-action";
import type { VendorOrder } from "./vendor-order";

function bodyOf(action: OrderAction, reason?: string, preparationMinutes?: number) {
  if (actionRequiresReason(action)) return { reason };
  if (action === "accept") return { preparationMinutes };
  return undefined;
}

export function runOrderAction(
  orderId: string,
  action: OrderAction,
  reason?: string,
  preparationMinutes?: number,
): Promise<VendorOrder> {
  return clientFetch<VendorOrder>(`/api/orders/${orderId}/${action}`, {
    method: "POST",
    body: bodyOf(action, reason, preparationMinutes),
  });
}
