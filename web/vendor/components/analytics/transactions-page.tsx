"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Receipt } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PaymentStatusChip } from "@/components/analytics/payment-status-chip";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError } from "@/components/analytics/report-state";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { OrderDetailSheet } from "@/components/orders/order-detail-sheet";
import { formatFranc, formatNumber } from "@/lib/analytics/format";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { REPORT_REFETCH_INTERVAL_MS, fetchTransactions } from "@/lib/analytics/queries";
import { REPORTS_KEY } from "@/lib/analytics/hooks";
import type { PaymentStatus } from "@/lib/analytics/payment-status";
import { cn } from "@/lib/utils";

const PAGE_SIZE = 20;

type Filter = { id: string; label: string; statuses: PaymentStatus[] };

const FILTERS: Filter[] = [
  { id: "all", label: "All", statuses: [] },
  { id: "paid", label: "Paid", statuses: ["CAPTURED"] },
  { id: "refunded", label: "Refunded", statuses: ["REFUNDED", "REFUND_PENDING", "REFUND_FAILED"] },
];

const DATE_TIME = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit", timeZone: "UTC" });

export function TransactionsPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const [filter, setFilter] = useState<Filter>(FILTERS[0]);
  const [page, setPage] = useState(0);
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null);

  const query = useQuery({
    queryKey: [...REPORTS_KEY, "transactions", period.from, period.to, filter.id, page],
    queryFn: () => fetchTransactions({ period, statuses: filter.statuses, page, size: PAGE_SIZE }),
    placeholderData: keepPreviousData,
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
  });
  const ledger = query.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Transactions"
        description="Every customer payment for your orders, and every refund."
        action={
          <PeriodPicker
            period={period}
            onChange={(next) => {
              setPeriod(next);
              setPage(0);
            }}
          />
        }
      />

      {ledger ? (
        <div className="grid gap-4 sm:grid-cols-3">
          <KpiTile
            label="Collected from customers"
            value={formatFranc(ledger.totals.collectedAmount)}
            caption={`${formatNumber(ledger.totals.collectedCount)} ${ledger.totals.collectedCount === 1 ? "payment" : "payments"}`}
          />
          <KpiTile
            label="Refunded to customers"
            value={formatFranc(ledger.totals.refundedAmount)}
            caption={`${formatNumber(ledger.totals.refundedCount)} ${ledger.totals.refundedCount === 1 ? "refund" : "refunds"}`}
          />
          <KpiTile
            label="Refunds in progress"
            value={formatNumber(ledger.totals.refundsPending + ledger.totals.refundsFailed)}
            caption="Being returned to the customer"
          />
        </div>
      ) : null}

      <div className="flex flex-wrap gap-1.5" role="group" aria-label="Show">
        {FILTERS.map((option) => (
          <button
            key={option.id}
            type="button"
            aria-pressed={filter.id === option.id}
            onClick={() => {
              setFilter(option);
              setPage(0);
            }}
            className={cn(
              "rounded-full border px-3 py-1 text-sm transition-colors",
              filter.id === option.id ? "border-primary bg-primary text-primary-foreground" : "text-muted-foreground hover:bg-muted",
            )}
          >
            {option.label}
          </button>
        ))}
      </div>

      {query.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
        </div>
      ) : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {ledger && ledger.items.length === 0 ? (
        <EmptyState icon={Receipt} title="No transactions" description="Payments appear here as soon as customers pay. Try another period or filter." />
      ) : null}

      {ledger && ledger.items.length > 0 ? (
        <div className="overflow-hidden rounded-xl border bg-card">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Paid</TableHead>
                <TableHead>Order</TableHead>
                <TableHead className="text-right">Customer paid</TableHead>
                <TableHead className="text-right">Your share</TableHead>
                <TableHead>Status</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {ledger.items.map((transaction) => (
                <TableRow key={transaction.paymentId} className="cursor-pointer" onClick={() => setSelectedOrderId(transaction.orderId)}>
                  <TableCell className="text-muted-foreground tabular-nums">
                    {DATE_TIME.format(new Date(transaction.capturedAt ?? transaction.createdAt))}
                  </TableCell>
                  <TableCell className="font-medium">{transaction.orderReference ?? "—"}</TableCell>
                  <TableCell className="text-right tabular-nums">{formatFranc(transaction.charged)}</TableCell>
                  <TableCell className="text-right font-medium tabular-nums">{formatFranc(transaction.restaurantShare)}</TableCell>
                  <TableCell>
                    <PaymentStatusChip status={transaction.status} />
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      ) : null}

      {ledger && ledger.total > 0 ? <PaginationBar page={page} size={PAGE_SIZE} total={ledger.total} onPageChange={setPage} /> : null}

      <p className="text-xs text-muted-foreground">
        &ldquo;Customer paid&rdquo; includes the delivery fee and Naddina&rsquo;s commission. &ldquo;Your share&rdquo; is the price of your dishes.
      </p>

      <OrderDetailSheet orderId={selectedOrderId} onClose={() => setSelectedOrderId(null)} />
    </div>
  );
}
