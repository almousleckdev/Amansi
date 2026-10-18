import type { DeliveryStatus } from "@/lib/deliveries/delivery-status";

export type VendorTracking = {
  deliveryId: string;
  status: DeliveryStatus;
  driverFirstName: string | null;
  restaurant: { name: string; latitude: number; longitude: number };
  riderPosition: { latitude: number; longitude: number; reportedAt: string } | null;
};
