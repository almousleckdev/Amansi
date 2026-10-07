import type { DeliveryGroup } from "./delivery-group";
import type { DeliveryStatus } from "./delivery-status";

export const DELIVERIES_PAGE_SIZE = 20;
export const DELIVERIES_REFETCH_INTERVAL_MS = 15_000;

export const DELIVERY_STATUS_LABELS: Record<DeliveryStatus, string> = {
  UNASSIGNED: "Looking for a rider",
  ASSIGNED: "Rider assigned",
  EN_ROUTE_TO_VENDOR: "Going to the restaurant",
  ARRIVED_AT_VENDOR: "At the restaurant",
  PICKED_UP: "Picked up",
  EN_ROUTE_TO_CUSTOMER: "On the way to the customer",
  ARRIVED_AT_CUSTOMER: "At the customer",
  DELIVERED: "Delivered",
  DISPATCH_FAILED: "No rider found",
  CANCELLED: "Cancelled",
};

export const DELIVERY_GROUP_STATUSES: Record<DeliveryGroup, DeliveryStatus[]> = {
  ATTENTION: ["UNASSIGNED", "DISPATCH_FAILED"],
  IN_PROGRESS: ["ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR", "PICKED_UP", "EN_ROUTE_TO_CUSTOMER", "ARRIVED_AT_CUSTOMER"],
  DELIVERED: ["DELIVERED"],
  CANCELLED: ["CANCELLED"],
};

export const DELIVERY_GROUP_OPTIONS: { value: DeliveryGroup; label: string }[] = [
  { value: "ATTENTION", label: "Needs a rider" },
  { value: "IN_PROGRESS", label: "In progress" },
  { value: "DELIVERED", label: "Delivered" },
  { value: "CANCELLED", label: "Cancelled" },
];

export const TIMELINE_STEPS: DeliveryStatus[] = [
  "ASSIGNED",
  "EN_ROUTE_TO_VENDOR",
  "ARRIVED_AT_VENDOR",
  "PICKED_UP",
  "EN_ROUTE_TO_CUSTOMER",
  "ARRIVED_AT_CUSTOMER",
  "DELIVERED",
];

export function deliveryNeedsRider(status: DeliveryStatus): boolean {
  return status === "UNASSIGNED" || status === "DISPATCH_FAILED";
}

export function deliveryStatusVariant(status: DeliveryStatus): "default" | "secondary" | "destructive" | "outline" {
  if (status === "DISPATCH_FAILED") return "destructive";
  if (status === "UNASSIGNED") return "outline";
  if (status === "DELIVERED" || status === "CANCELLED") return "secondary";
  return "default";
}

export function minutesSince(iso: string, now: number): number {
  return Math.max(0, Math.floor((now - new Date(iso).getTime()) / 60_000));
}

export function formatAge(minutes: number): string {
  if (minutes < 1) return "just now";
  if (minutes < 60) return `${minutes} min`;
  const hours = Math.floor(minutes / 60);
  return `${hours} h ${minutes % 60} min`;
}
