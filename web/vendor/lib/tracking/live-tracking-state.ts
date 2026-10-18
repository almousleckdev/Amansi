import type { DeliveryStatus } from "@/lib/deliveries/delivery-status";
import type { TrackingEndReason } from "./tracking-end-reason";

export type LiveTrackingState = {
  status: DeliveryStatus;
  position: { latitude: number; longitude: number; recordedAt: string } | null;
  ended: TrackingEndReason | null;
};
