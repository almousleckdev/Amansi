import type { LocationStatus } from "./location-status";

export const SERVICE_AREAS_PAGE_SIZE = 20;

export const LOCATION_STATUS_LABELS: Record<LocationStatus, string> = {
  OPEN: "Open",
  CLOSED: "Closed",
  TEMPORARILY_UNAVAILABLE: "Temporarily unavailable",
};

export const LOCATION_STATUS_OPTIONS = (Object.keys(LOCATION_STATUS_LABELS) as LocationStatus[]).map((value) => ({
  value,
  label: LOCATION_STATUS_LABELS[value],
}));

export const MIN_RADIUS_OPTIONS = [3, 5, 10, 15].map((km) => ({ value: String(km * 1000), label: `${km} km or more` }));

export function formatKilometres(meters: number): string {
  const km = meters / 1000;
  return `${Number.isInteger(km) ? km : km.toFixed(1)} km`;
}
