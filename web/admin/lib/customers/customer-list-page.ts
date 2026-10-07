import type { CustomerSummary } from "./customer-summary";

export type CustomerListPage = {
  items: CustomerSummary[];
  total: number;
  page: number;
  size: number;
};
