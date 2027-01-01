export function formatOrderTime(value: string | null): string | null {
  return value ? new Date(value).toLocaleString() : null;
}
