import { describe, expect, it } from "vitest";
import { initialTrackingState } from "./initial-tracking-state";
import type { VendorTracking } from "./vendor-tracking";

const tracking: VendorTracking = {
  deliveryId: "d-1",
  status: "EN_ROUTE_TO_VENDOR",
  driverFirstName: "Moussa",
  restaurant: { name: "Le Jardin", latitude: 12.64, longitude: -8.0 },
  riderPosition: { latitude: 12.65, longitude: -8.01, reportedAt: "2026-10-18T10:00:04Z" },
};

describe("initialTrackingState", () => {
  it("starts from the status and the position the server knows", () => {
    expect(initialTrackingState(tracking)).toEqual({
      status: "EN_ROUTE_TO_VENDOR",
      position: { latitude: 12.65, longitude: -8.01, recordedAt: "2026-10-18T10:00:04Z" },
      ended: null,
    });
  });

  it("has no position when the server knows none", () => {
    expect(initialTrackingState({ ...tracking, riderPosition: null }).position).toBeNull();
  });
});
