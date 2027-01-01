import type { AdminTableOrder } from "./admin-table-order";

export type AdminTableOrderPage = { items: AdminTableOrder[]; page: number; size: number; total: number };
