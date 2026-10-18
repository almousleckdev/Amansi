import type { DeliveryStatus } from "@/lib/deliveries/delivery-status";
import type { TrackingEvent } from "./tracking-event";
import type { TrackingEndReason } from "./tracking-end-reason";

const STATUSES: ReadonlySet<string> = new Set<DeliveryStatus>([
  "UNASSIGNED",
  "ASSIGNED",
  "EN_ROUTE_TO_VENDOR",
  "ARRIVED_AT_VENDOR",
  "PICKED_UP",
  "EN_ROUTE_TO_CUSTOMER",
  "ARRIVED_AT_CUSTOMER",
  "DELIVERED",
  "DISPATCH_FAILED",
  "CANCELLED",
]);

const END_REASONS: ReadonlySet<string> = new Set<TrackingEndReason>(["DELIVERED", "CANCELLED"]);

function isFiniteNumber(value: unknown): value is number {
  return typeof value === "number" && Number.isFinite(value);
}

export function parseTrackingEvent(body: string): TrackingEvent | null {
  let json: unknown;
  try {
    json = JSON.parse(body);
  } catch {
    return null;
  }
  if (typeof json !== "object" || json === null) return null;
  const record = json as Record<string, unknown>;
  const deliveryId = record.deliveryId;
  if (typeof deliveryId !== "string") return null;

  switch (record.type) {
    case "POSITION": {
      const { latitude, longitude, accuracyMeters, recordedAt } = record;
      if (
        !isFiniteNumber(latitude) ||
        !isFiniteNumber(longitude) ||
        !isFiniteNumber(accuracyMeters) ||
        typeof recordedAt !== "string" ||
        Number.isNaN(Date.parse(recordedAt))
      ) {
        return null;
      }
      return { type: "POSITION", deliveryId, latitude, longitude, accuracyMeters, recordedAt };
    }
    case "STATUS":
      return typeof record.status === "string" && STATUSES.has(record.status)
        ? { type: "STATUS", deliveryId, status: record.status as DeliveryStatus }
        : null;
    case "ENDED":
      return typeof record.reason === "string" && END_REASONS.has(record.reason)
        ? { type: "ENDED", deliveryId, reason: record.reason as TrackingEndReason }
        : null;
    default:
      return null;
  }
}
