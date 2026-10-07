import type { ReportPeriod } from "./report-period";
import type { Figures } from "./figures";
import type { Day } from "./day";
import type { BusinessSales } from "./business-sales";

export type CommissionsReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  daily: Day[];
  businesses: BusinessSales[];
};
