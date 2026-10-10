import type { DayHours } from "./day-hours";

export function openingHoursIssues(hours: DayHours[]) {
  return {
    noOpenDay: hours.every((day) => !day.isOpen),
    invalidDayIndexes: hours.flatMap((day, index) =>
      day.isOpen && !(day.opensAt && day.closesAt && day.opensAt !== day.closesAt) ? [index] : [],
    ),
  };
}
