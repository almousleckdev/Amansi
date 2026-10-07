import { clientFetch } from "@/lib/api/client";
import { periodQuery } from "./period-dates";
import { type Period } from "./period";
import type { AdminLedger } from "./admin-ledger";
import type { BalancesPage } from "./balances-page";
import type { BusinessPayout } from "./business-payout";
import type { CommissionsReport } from "./commissions-report";
import type { OverviewReport } from "./overview-report";
import type { PaymentStatus } from "./payment-status";
import type { PayoutOrdersPage } from "./payout-orders-page";
import type { PlatformSalesReport } from "./platform-sales-report";

export const REPORT_REFETCH_INTERVAL_MS = 60_000;

export const fetchOverview = (period: Period) =>
  clientFetch<OverviewReport>(`/api/reports/overview?${periodQuery(period)}`);

export const fetchPlatformSales = (period: Period) =>
  clientFetch<PlatformSalesReport>(`/api/reports/sales?${periodQuery(period)}`);

export const fetchCommissions = (period: Period) =>
  clientFetch<CommissionsReport>(`/api/reports/commissions?${periodQuery(period)}`);

export const fetchPayouts = (page: number, size: number) =>
  clientFetch<BalancesPage>(`/api/reports/payouts?page=${page}&size=${size}`);

export const fetchPayoutDetail = (businessId: string) =>
  clientFetch<BusinessPayout>(`/api/reports/payouts/${encodeURIComponent(businessId)}`);

export const fetchPayoutOrders = (businessId: string, page: number, size: number) =>
  clientFetch<PayoutOrdersPage>(`/api/reports/payouts/${encodeURIComponent(businessId)}/orders?page=${page}&size=${size}`);

export type TransactionsQuery = { period: Period; statuses: PaymentStatus[]; page: number; size: number };

export function buildTransactionsPath({ period, statuses, page, size }: TransactionsQuery): string {
  const params = new URLSearchParams({ from: period.from, to: period.to, page: String(page), size: String(size) });
  if (statuses.length > 0) params.set("status", statuses.join(","));
  return `/api/reports/transactions?${params.toString()}`;
}

export const fetchTransactions = (query: TransactionsQuery) => clientFetch<AdminLedger>(buildTransactionsPath(query));

export const retryRefund = (paymentId: string) =>
  clientFetch<unknown>(`/api/payments/${paymentId}/refund`, { method: "POST" });
