export function closesNextDay(opensAt: string, closesAt: string): boolean {
  return Boolean(opensAt && closesAt && closesAt < opensAt);
}
