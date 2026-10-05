import type { Money } from "@/lib/menu/types";

export type OrderStatus = "PLACED" | "ACCEPTED" | "PREPARING" | "READY_FOR_PICKUP" | "DELIVERED" | "REJECTED" | "CANCELLED";

export type OrderAction = "accept" | "reject" | "prepare" | "ready" | "cancel";

export type OrderSort = "newest" | "oldest";

export type OrderLine = {
  productName: string;
  imageUrl: string | null;
  options: { name: string }[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};

export type OrderDelivery = {
  recipientName: string | null;
  recipientPhone: string | null;
  landmark: string;
  street: string | null;
  neighborhood: string | null;
  city: string | null;
  buildingDetails: string | null;
  note: string | null;
};

export type VendorOrder = {
  id: string;
  reference: string;
  status: OrderStatus;
  statusReason: string | null;
  location: { id: string; name: string };
  delivery: OrderDelivery;
  lines: OrderLine[];
  subtotal: Money;
  placedAt: string;
  paidAt: string | null;
  acceptedAt: string | null;
  preparingAt: string | null;
  readyAt: string | null;
  deliveredAt: string | null;
  rejectedAt: string | null;
  cancelledAt: string | null;
  respondBy: string | null;
};

export type OrderPage = { items: VendorOrder[]; page: number; size: number; total: number };

export type OrderCounts = Record<OrderStatus, number>;
