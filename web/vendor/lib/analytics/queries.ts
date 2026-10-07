import { clientFetch } from "@/lib/api/client";
import { periodQuery } from "./period-dates";
import { type Period } from "./period";
import type { CustomersReport } from "./customers-report";
import type { EarningsReport } from "./earnings-report";
import type { PaymentStatus } from "./payment-status";
import type { SalesReport } from "./sales-report";
import type { VendorLedger } from "./vendor-ledger";

export const REPORT_REFETCH_INTERVAL_MS = 60_000;

export const fetchSales = (period: Period) => clientFetch<SalesReport>(`/api/reports/sales?${periodQuery(period)}`);

export const fetchCustomers = (period: Period) =>
  clientFetch<CustomersReport>(`/api/reports/customers?${periodQuery(period)}`);

export const fetchEarnings = (period: Period) =>
  clientFetch<EarningsReport>(`/api/reports/earnings?${periodQuery(period)}`);

export type TransactionsQuery = { period: Period; statuses: PaymentStatus[]; page: number; size: number };

export function buildTransactionsPath({ period, statuses, page, size }: TransactionsQuery): string {
  const params = new URLSearchParams({ from: period.from, to: period.to, page: String(page), size: String(size) });
  if (statuses.length > 0) params.set("status", statuses.join(","));
  return `/api/reports/transactions?${params.toString()}`;
}

export const fetchTransactions = (query: TransactionsQuery) => clientFetch<VendorLedger>(buildTransactionsPath(query));
