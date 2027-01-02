import type { ReportPeriod } from "./report-period";
import type { ChannelSales } from "./channel-sales";
import type { Figures } from "./figures";
import type { Day } from "./day";
import type { Product } from "./product";
import type { HourCell } from "./hour-cell";
import type { LocationSales } from "./location-sales";

export type SalesReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  daily: Day[];
  topProducts: Product[];
  hourly: HourCell[];
  locations: LocationSales[];
  delivery: ChannelSales;
  table: ChannelSales;
};
