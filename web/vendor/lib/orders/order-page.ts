import type { VendorOrder } from "./vendor-order";

export type OrderPage = { items: VendorOrder[]; page: number; size: number; total: number };
