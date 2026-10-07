import type { ReportPeriod } from "./report-period";
import type { CustomerCounts } from "./customer-counts";
import type { CustomerDay } from "./customer-day";
import type { FrequencyBucket } from "./frequency-bucket";

export type CustomersReport = {
  currency: string;
  period: ReportPeriod;
  current: CustomerCounts;
  previous: CustomerCounts;
  orders: number;
  previousOrders: number;
  ordersPerCustomer: number;
  previousOrdersPerCustomer: number;
  daily: CustomerDay[];
  frequency: FrequencyBucket[];
};
