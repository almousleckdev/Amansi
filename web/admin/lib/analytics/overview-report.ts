import type { ReportPeriod } from "./report-period";
import type { Figures } from "./figures";
import type { Day } from "./day";
import type { BusinessSales } from "./business-sales";
import type { CustomerCounts } from "./customer-counts";

export type OverviewReport = {
  currency: string;
  period: ReportPeriod;
  current: Figures;
  previous: Figures;
  customers: CustomerCounts;
  previousCustomers: CustomerCounts;
  activeBusinesses: number;
  previousActiveBusinesses: number;
  daily: Day[];
  topBusinesses: BusinessSales[];
  pipeline: Record<"PENDING_PAYMENT" | "PLACED" | "ACCEPTED" | "PREPARING" | "READY_FOR_PICKUP", number>;
};
