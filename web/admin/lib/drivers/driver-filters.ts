import { DateRange } from "@/lib/filters/date-range";
import type { DriverAccountStatus } from "./driver-account-status";
import type { ApplicationState } from "./application-state";

export type DriverFilters = {
  status: DriverAccountStatus | "ALL";
  application: ApplicationState | "ALL";
  city: string;
  registered: DateRange;
  search: string;
};
