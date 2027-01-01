import { ORDER_STATUS_LABELS, orderStatusVariant } from "./presentation";
import type { TableOrder } from "./table-order";
import type { TableOrderStatus } from "./table-order-status";
import type { TablePayment } from "./table-payment";

export const TABLE_PAYMENT_LABELS: Record<TablePayment, string> = { APP: "In the app", CASH: "Cash" };

export const TABLE_PAYMENT_OPTIONS = (Object.keys(TABLE_PAYMENT_LABELS) as TablePayment[]).map((value) => ({
  value,
  label: TABLE_PAYMENT_LABELS[value],
}));

export function tableOrderStatusLabel(status: TableOrderStatus): string {
  if (status === "SERVED") return "Served";
  return status === "PLACED" ? "Waiting for the restaurant" : ORDER_STATUS_LABELS[status];
}

export function tableOrderStatusVariant(status: TableOrderStatus): ReturnType<typeof orderStatusVariant> {
  return status === "SERVED" ? "outline" : orderStatusVariant(status);
}

export function tablePaymentLabel({ payment, paidAt }: Pick<TableOrder, "payment" | "paidAt">): string {
  return `${TABLE_PAYMENT_LABELS[payment]}, ${paidAt ? "paid" : "not paid"}`;
}
