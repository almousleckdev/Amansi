import { clientFetch } from "@/lib/api/client";
import type { TrackingTicket } from "./tracking-ticket";
import type { VendorTracking } from "./vendor-tracking";

const BASE = "/api/delivery-tracking";

export const fetchTrackingTicket = () => clientFetch<TrackingTicket>(`${BASE}/ticket`, { method: "POST" });

export const fetchVendorTracking = (orderId: string) => clientFetch<VendorTracking>(`${BASE}/orders/${orderId}`);
