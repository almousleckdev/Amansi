import type { OrderAction } from "./order-action";
import type { OrderStatus } from "./order-status";

export const ACTIVE_STATUSES: OrderStatus[] = ["PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP"];
export const HISTORY_STATUSES: OrderStatus[] = ["DELIVERED", "REJECTED", "CANCELLED"];
export const ALL_STATUSES: OrderStatus[] = [...ACTIVE_STATUSES, ...HISTORY_STATUSES];
export const NEW_STATUSES: OrderStatus[] = ["PLACED"];
export const PREPARING_STATUSES: OrderStatus[] = ["ACCEPTED", "PREPARING"];
export const READY_STATUSES: OrderStatus[] = ["READY_FOR_PICKUP"];

export const ORDER_STATUS_LABELS: Record<OrderStatus, string> = {
  PLACED: "New",
  ACCEPTED: "Accepted",
  PREPARING: "Preparing",
  READY_FOR_PICKUP: "Ready for pickup",
  DELIVERED: "Delivered",
  REJECTED: "Rejected",
  CANCELLED: "Cancelled",
};

export const ORDER_ACTION_LABELS: Record<OrderAction, string> = {
  accept: "Accept",
  reject: "Reject",
  prepare: "Start preparing",
  ready: "Mark ready",
  cancel: "Cancel order",
};

export function orderStatusVariant(status: OrderStatus): "default" | "secondary" | "destructive" | "outline" {
  switch (status) {
    case "PLACED":
      return "default";
    case "ACCEPTED":
    case "PREPARING":
      return "secondary";
    case "READY_FOR_PICKUP":
    case "DELIVERED":
      return "outline";
    case "REJECTED":
    case "CANCELLED":
      return "destructive";
  }
}

export function availableActions(status: OrderStatus): OrderAction[] {
  switch (status) {
    case "PLACED":
      return ["accept", "reject"];
    case "ACCEPTED":
      return ["prepare", "cancel"];
    case "PREPARING":
      return ["ready"];
    default:
      return [];
  }
}

export function actionRequiresReason(action: OrderAction): boolean {
  return action === "reject" || action === "cancel";
}
