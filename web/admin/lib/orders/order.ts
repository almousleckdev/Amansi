import type { Money } from "./money";
import type { OrderStatus } from "./order-status";
import type { OrderLine } from "./order-line";
import type { OrderDelivery } from "./order-delivery";

export type Order = {
  id: string;
  reference: string;
  status: OrderStatus;
  business: { id: string; displayName: string; logoUrl: string | null };
  location: { id: string; name: string };
  delivery: OrderDelivery;
  lines: OrderLine[];
  subtotal: Money;
  deliveryFee: Money;
  commission: Money;
  total: Money;
  placedAt: string;
  paidAt: string | null;
  acceptedAt: string | null;
  preparingAt: string | null;
  readyAt: string | null;
  deliveredAt: string | null;
  rejectedAt: string | null;
  cancelledAt: string | null;
  statusReason: string | null;
};
