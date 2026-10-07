import type { PaymentStatus } from "./payment-status";

export type VendorTransaction = {
  paymentId: string;
  orderId: string;
  orderReference: string | null;
  status: PaymentStatus;
  charged: number;
  restaurantShare: number;
  deliveryFee: number;
  serviceFee: number;
  createdAt: string;
  capturedAt: string | null;
  refundedAt: string | null;
};
