import type { Money } from "./money";
import type { OrderStatus } from "./order-status";

export const ORDERS_PAGE_SIZE = 20;

export const ORDER_STATUS_LABELS: Record<OrderStatus, string> = {
  PENDING_PAYMENT: "Awaiting payment",
  PLACED: "Paid, waiting for the restaurant",
  ACCEPTED: "Accepted",
  PREPARING: "Preparing",
  READY_FOR_PICKUP: "Ready for pickup",
  DELIVERED: "Delivered",
  REJECTED: "Rejected",
  CANCELLED: "Cancelled",
};

export const ORDER_STATUS_FILTERS: { value: OrderStatus | "ALL"; label: string }[] = [
  { value: "ALL", label: "All" },
  { value: "PENDING_PAYMENT", label: "Awaiting payment" },
  { value: "PLACED", label: "New" },
  { value: "ACCEPTED", label: "Accepted" },
  { value: "PREPARING", label: "Preparing" },
  { value: "READY_FOR_PICKUP", label: "Ready" },
  { value: "DELIVERED", label: "Delivered" },
  { value: "REJECTED", label: "Rejected" },
  { value: "CANCELLED", label: "Cancelled" },
];

export const CANCEL_REASON_LABELS: Record<string, string> = {
  CUSTOMER_REQUEST: "Cancelled by the customer",
  PAYMENT_EXPIRED: "The customer did not pay in time",
  VENDOR_CANCELLED: "Cancelled by the restaurant",
  VENDOR_NO_RESPONSE: "The restaurant did not answer in time",
};

export function orderStatusVariant(status: OrderStatus): "default" | "secondary" | "destructive" | "outline" {
  switch (status) {
    case "PLACED":
      return "default";
    case "PENDING_PAYMENT":
    case "ACCEPTED":
    case "PREPARING":
      return "secondary";
    case "READY_FOR_PICKUP":
    case "DELIVERED":
      return "outline";
    case "REJECTED":
    case "CANCELLED":
      return "destructive";
  }
}

const CURRENCY_LABELS: Record<string, string> = { XOF: "FCFA", USD: "USD" };

export function formatMoney(money: Money): string {
  const label = CURRENCY_LABELS[money.currency] ?? money.currency;
  const decimals = money.currency === "USD" ? 2 : 0;
  const amount = money.amountMinorUnits / 10 ** decimals;
  return `${amount.toLocaleString("fr-FR", { minimumFractionDigits: decimals, maximumFractionDigits: decimals })} ${label}`;
}

export function formatDeliveryAddress(parts: {
  landmark: string;
  buildingDetails: string | null;
  street: string | null;
  neighborhood: string | null;
  city: string | null;
}): string {
  return [parts.landmark, parts.buildingDetails, parts.street, parts.neighborhood, parts.city]
    .map((part) => part?.trim())
    .filter((part): part is string => Boolean(part))
    .join(", ");
}

export function formatDistance(meters: number): string {
  return meters < 1000 ? `${meters} m` : `${(meters / 1000).toFixed(1)} km`;
}
