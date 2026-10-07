import { clientFetch } from "@/lib/api/client";
import type { VendorDeliveryPage } from "./vendor-delivery-page";

export const DELIVERIES_KEY = ["deliveries"] as const;
export const DELIVERIES_REFETCH_INTERVAL_MS = 30_000;

export function buildDeliveriesPath(page: number, size: number): string {
  return `/api/deliveries?page=${page}&size=${size}`;
}

export const fetchDeliveries = (page: number, size: number) =>
  clientFetch<VendorDeliveryPage>(buildDeliveriesPath(page, size));
