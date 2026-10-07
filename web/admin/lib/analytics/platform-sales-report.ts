import type { ReportPeriod } from "./report-period";
import type { Figures } from "./figures";
import type { Day } from "./day";
import type { Product } from "./product";
import type { HourCell } from "./hour-cell";
import type { BusinessSales } from "./business-sales";

export type PlatformSalesReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  daily: Day[];
  businesses: BusinessSales[];
  topProducts: Product[];
  hourly: HourCell[];
};
