import type { ReportPeriod } from "./report-period";
import type { Figures } from "./figures";
import type { Day } from "./day";
import type { LocationSales } from "./location-sales";

export type EarningsReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  lifetime: Figures;
  daily: Day[];
  locations: LocationSales[];
};
