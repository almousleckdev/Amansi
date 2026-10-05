import { clientFetch } from "@/lib/api/client";
import { periodQuery, type Period } from "./period";
import type {
  AdminLedger,
  BalancesPage,
  CommissionsReport,
  OverviewReport,
  PaymentStatus,
  PlatformSalesReport,
} from "./types";

export const REPORT_REFETCH_INTERVAL_MS = 60_000;

export const fetchOverview = (period: Period) =>
  clientFetch<OverviewReport>(`/api/reports/overview?${periodQuery(period)}`);

export const fetchPlatformSales = (period: Period) =>
  clientFetch<PlatformSalesReport>(`/api/reports/sales?${periodQuery(period)}`);

export const fetchCommissions = (period: Period) =>
  clientFetch<CommissionsReport>(`/api/reports/commissions?${periodQuery(period)}`);

export const fetchPayouts = (page: number, size: number) =>
  clientFetch<BalancesPage>(`/api/reports/payouts?page=${page}&size=${size}`);

export type TransactionsQuery = { period: Period; statuses: PaymentStatus[]; page: number; size: number };

export function buildTransactionsPath({ period, statuses, page, size }: TransactionsQuery): string {
  const params = new URLSearchParams({ from: period.from, to: period.to, page: String(page), size: String(size) });
  if (statuses.length > 0) params.set("status", statuses.join(","));
  return `/api/reports/transactions?${params.toString()}`;
}

export const fetchTransactions = (query: TransactionsQuery) => clientFetch<AdminLedger>(buildTransactionsPath(query));

export const retryRefund = (paymentId: string) =>
  clientFetch<unknown>(`/api/payments/${paymentId}/refund`, { method: "POST" });
