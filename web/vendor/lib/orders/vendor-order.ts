import type { Money } from "@/lib/menu/money";
import type { OrderStatus } from "./order-status";
import type { OrderLine } from "./order-line";
import type { OrderCustomer } from "./order-customer";
import type { OrderDelivery } from "./order-delivery";

export type VendorOrder = {
  id: string;
  reference: string;
  status: OrderStatus;
  statusReason: string | null;
  location: { id: string; name: string };
  customer: OrderCustomer | null;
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
  preparationMinutes: number | null;
  expediteRequestedAt: string | null;
};
