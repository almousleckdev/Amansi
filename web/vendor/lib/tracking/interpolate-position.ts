import type { MapPosition } from "./map-position";

export function interpolatePosition(from: MapPosition, to: MapPosition, progress: number): MapPosition {
  const ratio = Math.min(1, Math.max(0, progress));
  return { lat: from.lat + (to.lat - from.lat) * ratio, lng: from.lng + (to.lng - from.lng) * ratio };
}
