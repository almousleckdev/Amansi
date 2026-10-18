import type { DeliveryStatus } from "./delivery-status";

export const DELIVERY_STATUS_LABELS: Record<DeliveryStatus, string> = {
  UNASSIGNED: "Finding a rider",
  ASSIGNED: "Rider assigned",
  EN_ROUTE_TO_VENDOR: "Rider on the way to you",
  ARRIVED_AT_VENDOR: "Rider at your restaurant",
  PICKED_UP: "Picked up",
  EN_ROUTE_TO_CUSTOMER: "On the way to the customer",
  ARRIVED_AT_CUSTOMER: "At the customer",
  DELIVERED: "Delivered",
  DISPATCH_FAILED: "No rider found",
  CANCELLED: "Cancelled",
};
