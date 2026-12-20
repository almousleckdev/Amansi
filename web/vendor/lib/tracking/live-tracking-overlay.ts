import type { LiveTrackingState } from "./live-tracking-state";

export type LiveTrackingOverlay = {
  deliveryId: string;
  basedOn: number;
  state: LiveTrackingState;
};
