import type { LiveTrackingState } from "./live-tracking-state";
import type { VendorTracking } from "./vendor-tracking";

export function initialTrackingState(tracking: VendorTracking): LiveTrackingState {
  const position = tracking.riderPosition;
  return {
    status: tracking.status,
    position: position ? { latitude: position.latitude, longitude: position.longitude, recordedAt: position.reportedAt } : null,
    ended: null,
  };
}
