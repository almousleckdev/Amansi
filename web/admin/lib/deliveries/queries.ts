import { clientFetch } from "@/lib/api/client";
import { DELIVERIES_PAGE_SIZE, DELIVERY_GROUP_STATUSES } from "./presentation";
import type { AdminDelivery } from "./admin-delivery";
import type { ArrivalProof } from "./arrival-proof";
import type { DeliveryGroup } from "./delivery-group";
import type { DeliveryPage } from "./delivery-page";
import type { DeliveryStatus } from "./delivery-status";

export const DELIVERIES_KEY = ["deliveries"] as const;

export function deliveriesPath(statuses: DeliveryStatus[], page: number, size = DELIVERIES_PAGE_SIZE): string {
  const params = new URLSearchParams({ page: String(page), size: String(size) });
  for (const status of statuses) params.append("status", status);
  return `/api/deliveries?${params.toString()}`;
}

export const statusesOf = (group: DeliveryGroup | "ALL"): DeliveryStatus[] =>
  group === "ALL" ? [] : DELIVERY_GROUP_STATUSES[group];

export const fetchDeliveries = (statuses: DeliveryStatus[], page: number, size?: number) =>
  clientFetch<DeliveryPage>(deliveriesPath(statuses, page, size));

export const fetchDelivery = (id: string) => clientFetch<AdminDelivery>(`/api/deliveries/${encodeURIComponent(id)}`);

export const arrivalProofKey = (id: string) => [...DELIVERIES_KEY, id, "arrival-proof"] as const;

export const fetchArrivalProof = (id: string) =>
  clientFetch<ArrivalProof | null>(`/api/deliveries/${encodeURIComponent(id)}/arrival-proof`);

export const redispatchDelivery = (id: string) =>
  clientFetch<AdminDelivery>(`/api/deliveries/${encodeURIComponent(id)}/redispatch`, { method: "POST" });

export const unlockDeliveryCode = (id: string, reason: string) =>
  clientFetch<AdminDelivery>(`/api/deliveries/${encodeURIComponent(id)}/unlock-code`, { method: "POST", body: { reason } });

export const forceCompleteDelivery = (id: string, reason: string) =>
  clientFetch<AdminDelivery>(`/api/deliveries/${encodeURIComponent(id)}/force-complete`, { method: "POST", body: { reason } });

export const assignDelivery = (id: string, driverId: string) =>
  clientFetch<AdminDelivery>(`/api/deliveries/${encodeURIComponent(id)}/assign`, { method: "POST", body: { driverId } });
