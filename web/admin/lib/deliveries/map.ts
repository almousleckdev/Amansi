import type { AdminDelivery } from "./admin-delivery";

export type MapPin = { position: { lat: number; lng: number }; label: string; title: string };

const BEFORE_PICKUP = new Set(["UNASSIGNED", "DISPATCH_FAILED", "ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR"]);

export function mapPinOf(delivery: AdminDelivery): MapPin {
  const waitingAtRestaurant = BEFORE_PICKUP.has(delivery.status);
  const point = waitingAtRestaurant ? delivery.pickup : delivery.dropoff;
  return {
    position: { lat: point.latitude, lng: point.longitude },
    label: waitingAtRestaurant ? "R" : "C",
    title: waitingAtRestaurant ? `pickup at ${delivery.pickup.name}` : `delivery to ${delivery.dropoff.landmark}`,
  };
}
