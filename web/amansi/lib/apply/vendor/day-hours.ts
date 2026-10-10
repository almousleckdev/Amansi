import type { DayOfWeek } from "./day-of-week";

export type DayHours = {
  day: DayOfWeek;
  isOpen: boolean;
  opensAt: string;
  closesAt: string;
};
