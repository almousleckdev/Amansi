import { DAYS_OF_WEEK } from "@/lib/validation/registration-schema";
import { type DayHours } from "@/lib/validation/day-hours";
import type { ApiDayHours } from "./api-day-hours";

const DEFAULT_OPENS_AT = "08:00";
const DEFAULT_CLOSES_AT = "22:00";

export function toDayHours(hours: ApiDayHours[]): DayHours[] {
  return DAYS_OF_WEEK.map((day) => {
    const match = hours.find((entry) => entry.dayOfWeek === day);
    return match
      ? { day, isOpen: true, opensAt: match.opensAt.slice(0, 5), closesAt: match.closesAt.slice(0, 5) }
      : { day, isOpen: false, opensAt: DEFAULT_OPENS_AT, closesAt: DEFAULT_CLOSES_AT };
  });
}

export function toApiHours(days: DayHours[]): ApiDayHours[] {
  return days
    .filter((day) => day.isOpen)
    .map((day) => ({ dayOfWeek: day.day, opensAt: day.opensAt, closesAt: day.closesAt }));
}
