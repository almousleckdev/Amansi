import { describe, expect, it } from "vitest";
import { mapPinOf } from "./map";
import type { AdminDelivery } from "./admin-delivery";

const base = {
  pickup: { name: "Chez Awa", address: "", phoneNumber: null, latitude: 12.6, longitude: -8.0 },
  dropoff: { landmark: "Blue gate", address: "", note: null, recipientName: null, recipientPhone: null, latitude: 12.7, longitude: -8.1 },
} as AdminDelivery;

describe("mapPinOf", () => {
  it("marks the restaurant until the order is picked up", () => {
    for (const status of ["UNASSIGNED", "ASSIGNED", "ARRIVED_AT_VENDOR"] as const) {
      expect(mapPinOf({ ...base, status })).toMatchObject({ label: "R", position: { lat: 12.6, lng: -8.0 } });
    }
  });

  it("marks the customer once the order is on the road", () => {
    for (const status of ["PICKED_UP", "EN_ROUTE_TO_CUSTOMER", "ARRIVED_AT_CUSTOMER"] as const) {
      expect(mapPinOf({ ...base, status })).toMatchObject({ label: "C", position: { lat: 12.7, lng: -8.1 } });
    }
  });
});
