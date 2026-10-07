"use client";

import { useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Receipt } from "lucide-react";
import { toast } from "sonner";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { FilterBar } from "@/components/filters/filter-bar";
import { ALL_OPTIONS, FilterSelect } from "@/components/filters/filter-select";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportError } from "@/components/analytics/report-state";
import { ReportHeader } from "@/components/analytics/report-header";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { LedgerTable } from "@/components/finance/ledger-table";
import { OrderDetailSheet } from "@/components/orders/order-detail-sheet";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { useAuth } from "@/components/providers/auth-provider";
import { formatFranc, formatNumber } from "@/lib/analytics/format";
import { REPORTS_KEY } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { REPORT_REFETCH_INTERVAL_MS, fetchTransactions, retryRefund } from "@/lib/analytics/queries";
import type { PaymentStatus } from "@/lib/analytics/payment-status";
import { ApiError } from "@/types/api-error";

const PAGE_SIZE = 20;

export type LedgerFilter = { id: string; label: string; statuses: PaymentStatus[] };

type LedgerViewProps = {
  title: string;
  description: string;
  filters: LedgerFilter[];
  emptyTitle: string;
  emptyDescription: string;
  allowRefundRetry?: boolean;
};

export function LedgerView({ title, description, filters, emptyTitle, emptyDescription, allowRefundRetry = false }: LedgerViewProps) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const [filter, setFilter] = useState(filters[0]);
  const [page, setPage] = useState(0);
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null);
  const canRetry = allowRefundRetry && can("PAYMENT_REFUND");

  const query = useQuery({
    queryKey: [...REPORTS_KEY, "transactions", period.from, period.to, filter.id, page],
    queryFn: () => fetchTransactions({ period, statuses: filter.statuses, page, size: PAGE_SIZE }),
    placeholderData: keepPreviousData,
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
  });
  const ledger = query.data;

  const retry = useMutation({
    mutationFn: (paymentId: string) => retryRefund(paymentId),
    onSuccess: async () => {
      toast.success("Refund retried.");
      await queryClient.invalidateQueries({ queryKey: REPORTS_KEY });
    },
    onError: (error) => {
      toast.error(error instanceof ApiError ? error.message : "Could not retry the refund.");
    },
  });

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title={title}
        description={description}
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
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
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
            value={formatNumber(ledger.totals.refundsPending)}
            caption="Waiting for the payment provider"
          />
          <KpiTile
            label="Refunds that failed"
            value={formatNumber(ledger.totals.refundsFailed)}
            caption={ledger.totals.refundsFailed > 0 ? "Need an admin to retry them" : "Nothing to retry"}
          />
        </div>
      ) : null}

      {filters.length > 1 ? (
        <FilterBar
          search={
            <FilterSelect
              label="Show"
              allLabel={filters[0].label}
              value={filter.id === filters[0].id ? ALL_OPTIONS : filter.id}
              options={filters.slice(1).map((option) => ({ value: option.id, label: option.label }))}
              onChange={(value) => {
                setFilter(filters.find((option) => option.id === value) ?? filters[0]);
                setPage(0);
              }}
            />
          }
          activeCount={filter.id === filters[0].id ? 0 : 1}
          onClear={() => {
            setFilter(filters[0]);
            setPage(0);
          }}
        />
      ) : null}

      {query.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-12 w-full" />
        </div>
      ) : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {ledger && ledger.items.length === 0 ? <EmptyState icon={Receipt} title={emptyTitle} description={emptyDescription} /> : null}

      {ledger && ledger.items.length > 0 ? (
        <LedgerTable
          items={ledger.items}
          onSelect={setSelectedOrderId}
          onRetryRefund={canRetry ? (paymentId) => retry.mutate(paymentId) : undefined}
          retryingPaymentId={retry.isPending ? retry.variables : null}
        />
      ) : null}

      {ledger && ledger.total > 0 ? <PaginationBar page={page} size={PAGE_SIZE} total={ledger.total} onPageChange={setPage} /> : null}

      <OrderDetailSheet orderId={selectedOrderId} onClose={() => setSelectedOrderId(null)} />
    </div>
  );
}
