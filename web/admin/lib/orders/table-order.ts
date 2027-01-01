import type { Money } from "./money";
import type { OrderLine } from "./order-line";
import type { TableOrderStatus } from "./table-order-status";
import type { TablePayment } from "./table-payment";

export type TableOrder = {
  id: string;
  reference: string;
  status: TableOrderStatus;
  payment: TablePayment;
  total: Money;
  lines: OrderLine[];
  placedAt: string;
  paidAt: string | null;
  acceptedAt: string | null;
  preparingAt: string | null;
  servedAt: string | null;
  cancelReason: string | null;
  statusReason: string | null;
};
