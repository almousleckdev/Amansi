import type { DeliveryStatus } from "@/lib/deliveries/delivery-status";

export type TrackingStatusEvent = { type: "STATUS"; deliveryId: string; status: DeliveryStatus };
