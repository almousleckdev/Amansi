import type { Money } from "@/lib/orders/money";
import type { DeliveryStatus } from "./delivery-status";

export type AdminDelivery = {
  id: string;
  orderId: string;
  businessId: string;
  customerId: string;
  orderReference: string;
  status: DeliveryStatus;
  driverId: string | null;
  offersMade: number;
  deliveryCodeFailures: number;
  codeLocked: boolean;
  pickup: { name: string; address: string; phoneNumber: string | null; latitude: number; longitude: number };
  dropoff: {
    landmark: string;
    address: string;
    note: string | null;
    recipientName: string | null;
    recipientPhone: string | null;
    latitude: number;
    longitude: number;
  };
  deliveryFee: Money;
  driverEarning: Money;
  createdAt: string;
  reachedAt: Partial<Record<DeliveryStatus, string>>;
};
