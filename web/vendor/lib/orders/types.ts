import type { Money } from "@/lib/menu/types";

export type OrderStatus = "PLACED" | "ACCEPTED" | "PREPARING" | "READY_FOR_PICKUP" | "REJECTED" | "CANCELLED";

export type OrderAction = "accept" | "reject" | "prepare" | "ready" | "cancel";

export type OrderSort = "newest" | "oldest";

export type OrderLine = {
  productName: string;
  options: { name: string }[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};

export type VendorOrder = {
  id: string;
  reference: string;
  status: OrderStatus;
  statusReason: string | null;
  location: { id: string; name: string };
  lines: OrderLine[];
  subtotal: Money;
  placedAt: string;
  paidAt: string | null;
  acceptedAt: string | null;
  preparingAt: string | null;
  readyAt: string | null;
  rejectedAt: string | null;
  cancelledAt: string | null;
  respondBy: string | null;
};

export type OrderPage = { items: VendorOrder[]; page: number; size: number; total: number };

export type OrderCounts = Record<OrderStatus, number>;
