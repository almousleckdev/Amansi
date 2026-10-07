import type { PaymentStatus } from "./payment-status";

export type AdminTransaction = {
  paymentId: string;
  orderId: string;
  orderReference: string | null;
  businessName: string | null;
  status: PaymentStatus;
  amount: number;
  restaurantShare: number;
  deliveryFee: number;
  serviceFee: number;
  provider: string;
  providerReference: string;
  createdAt: string;
  capturedAt: string | null;
  refundedAt: string | null;
};
