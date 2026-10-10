export function remainingMs(respondBy: string, now: number): number {
  return Math.max(0, new Date(respondBy).getTime() - now);
}

export function formatCountdown(remaining: number): string {
  const totalSeconds = Math.floor(remaining / 1000);
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  return `${minutes}:${seconds.toString().padStart(2, "0")}`;
}
