import type { TrackingEndReason } from "./tracking-end-reason";

export type TrackingEndedEvent = { type: "ENDED"; deliveryId: string; reason: TrackingEndReason };
