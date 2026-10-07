export function respondFractionLeft(startedAt: string, respondBy: string, now: number): number {
  const start = new Date(startedAt).getTime();
  const end = new Date(respondBy).getTime();
  const total = end - start;
  if (total <= 0) return 0;
  return Math.min(1, Math.max(0, (end - now) / total));
}
