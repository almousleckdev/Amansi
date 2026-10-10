import { DAYS_OF_WEEK } from "./days-of-week";
import type { DayHours } from "./day-hours";

export const DEFAULT_OPENING_HOURS: DayHours[] = DAYS_OF_WEEK.map((day) => ({
  day,
  isOpen: true,
  opensAt: "08:00",
  closesAt: "22:00",
}));
