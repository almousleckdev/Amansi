import { toLocalDigits, MALI_LOCAL_NUMBER_LENGTH } from "@/lib/validation/mali-phone";

export const LONGEST_GUEST_NAME = 80;
export const MOST_GUESTS = 100;
const DAYS_AHEAD = 60;

export function operatingDay(now: Date, daysAhead = 0): string {
  const day = new Date(now);
  day.setUTCDate(day.getUTCDate() + daysAhead);
  return day.toISOString().slice(0, 10);
}

export function lastBookableDay(now: Date): string {
  return operatingDay(now, DAYS_AHEAD);
}

export function isCompletePhone(phone: string): boolean {
  return toLocalDigits(phone).length === MALI_LOCAL_NUMBER_LENGTH;
}
