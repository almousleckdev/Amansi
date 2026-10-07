import type { DeliveryStatus } from "./delivery-status";

export type VendorDelivery = {
  deliveryId: string;
  orderId: string;
  orderReference: string;
  status: DeliveryStatus;
  driverFirstName: string | null;
  dropoffLandmark: string;
  dropoffNeighborhood: string | null;
  itemCount: number;
  distanceMeters: number;
  createdAt: string;
  assignedAt: string | null;
  pickedUpAt: string | null;
  deliveredAt: string | null;
};
