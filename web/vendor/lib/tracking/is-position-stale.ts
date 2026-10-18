export const POSITION_STALE_AFTER_MS = 20_000;

export function isPositionStale(lastPositionAt: number | null, now: number): boolean {
  return lastPositionAt !== null && now - lastPositionAt > POSITION_STALE_AFTER_MS;
}
