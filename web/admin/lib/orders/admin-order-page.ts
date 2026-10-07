import type { AdminOrder } from "./admin-order";

export type AdminOrderPage = { items: AdminOrder[]; page: number; size: number; total: number };
