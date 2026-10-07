import type { AdminDelivery } from "./admin-delivery";

export type DeliveryPage = { items: AdminDelivery[]; page: number; size: number; total: number };
