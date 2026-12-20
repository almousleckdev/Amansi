import type { VendorTracking } from "./vendor-tracking";
import type { LiveTrackingState } from "./live-tracking-state";

export type LiveTracking = {
  tracking: VendorTracking;
  state: LiveTrackingState;
  connected: boolean;
  lastPositionAt: number | null;
};
