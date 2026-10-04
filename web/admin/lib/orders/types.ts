export type Money = { amountMinorUnits: number; currency: string };

export type OrderStatus =
  | "PENDING_PAYMENT"
  | "PLACED"
  | "ACCEPTED"
  | "PREPARING"
  | "READY_FOR_PICKUP"
  | "REJECTED"
  | "CANCELLED";

export type OrderLineOption = { id: string; name: string; priceDelta: Money };

export type OrderLine = {
  id: string;
  productId: string;
  productName: string;
  imageUrl: string | null;
  options: OrderLineOption[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};

export type OrderDelivery = {
  latitude: number;
  longitude: number;
  landmark: string;
  label: string | null;
  note: string | null;
  distanceMeters: number;
  recipientName: string | null;
  recipientPhone: string | null;
  street: string | null;
  neighborhood: string | null;
  city: string | null;
  buildingDetails: string | null;
};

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
  commissionRateBasisPoints: number;
  total: Money;
  placedAt: string;
  paidAt: string | null;
  acceptedAt: string | null;
  preparingAt: string | null;
  readyAt: string | null;
  rejectedAt: string | null;
  cancelledAt: string | null;
  statusReason: string | null;
};

export type AdminOrder = {
  customerId: string;
  cancelReason: string | null;
  order: Order;
};

export type AdminOrderPage = { items: AdminOrder[]; page: number; size: number; total: number };
