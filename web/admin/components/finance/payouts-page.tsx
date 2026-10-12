"use client";

import { useState } from "react";
import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { Card } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState } from "@/components/feedback/empty-state";
import { ReportError } from "@/components/analytics/report-state";
import { ReportHeader } from "@/components/analytics/report-header";
import { PaginationBar } from "@/components/navigation/pagination-bar";
import { formatFranc, formatNumber } from "@/lib/analytics/format";
import { REPORTS_KEY } from "@/lib/analytics/hooks";
import { REPORT_REFETCH_INTERVAL_MS, fetchPayouts } from "@/lib/analytics/queries";
import { Wallet } from "lucide-react";
import { PayoutDetailSheet } from "@/components/finance/payout-detail-sheet";

const PAGE_SIZE = 20;
const DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function PayoutsPage() {
  const [page, setPage] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const query = useQuery({
    queryKey: [...REPORTS_KEY, "payouts", page],
    queryFn: () => fetchPayouts(page, PAGE_SIZE),
    placeholderData: keepPreviousData,
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
  });
  const report = query.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Payouts"
        description="What Naddina owes each restaurant for the dishes of paid orders, minus refunds. Select a restaurant to see the orders behind its balance. No payout has been issued yet."
      />

      {query.isLoading ? <Skeleton className="h-32 w-full" /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 lg:grid-cols-3">
            <Card className="gap-3 p-6 lg:col-span-2">
              <p className="text-sm text-muted-foreground">Owed to restaurants</p>
              <p className="text-5xl leading-none font-semibold tracking-tight tabular-nums">{formatFranc(report.awaitingPayoutTotal)}</p>
              <p className="max-w-lg text-sm text-muted-foreground">
                Every restaurant keeps the full price of its dishes. Delivery fees and Naddina&rsquo;s commission are not part of this balance.
              </p>
            </Card>
            <Card className="justify-center gap-2 p-6">
              <dl className="space-y-2 text-sm">
                <div className="flex justify-between gap-3">
                  <dt className="text-muted-foreground">Restaurants with sales</dt>
                  <dd className="tabular-nums">{formatNumber(report.total)}</dd>
                </div>
                <div className="flex justify-between gap-3 border-t pt-2 font-medium">
                  <dt>Paid out so far</dt>
                  <dd className="tabular-nums">{formatFranc(0)}</dd>
                </div>
              </dl>
            </Card>
          </div>

          {report.items.length === 0 ? (
            <EmptyState icon={Wallet} title="No balances yet" description="Balances appear once a restaurant has a paid order." />
          ) : (
            <div className="overflow-hidden rounded-xl border bg-card">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Restaurant</TableHead>
                    <TableHead className="text-right">Orders kept</TableHead>
                    <TableHead className="text-right">Gross food sales</TableHead>
                    <TableHead className="text-right">Refunded</TableHead>
                    <TableHead className="text-right">Awaiting payout</TableHead>
                    <TableHead className="text-right">Last sale</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {report.items.map((balance) => (
                    <TableRow key={balance.id} className="cursor-pointer" onClick={() => setSelectedId(balance.id)}>
                      <TableCell className="font-medium">
                        <button
                          type="button"
                          onClick={(event) => {
                            event.stopPropagation();
                            setSelectedId(balance.id);
                          }}
                          className="text-left underline-offset-4 outline-none hover:underline focus-visible:underline"
                        >
                          {balance.name}
                        </button>
                      </TableCell>
                      <TableCell className="text-right tabular-nums">{formatNumber(balance.orders)}</TableCell>
                      <TableCell className="text-right tabular-nums">{formatFranc(balance.grossFoodSales)}</TableCell>
                      <TableCell className="text-right text-muted-foreground tabular-nums">{formatFranc(balance.refundedFoodSales)}</TableCell>
                      <TableCell className="text-right font-semibold tabular-nums">{formatFranc(balance.awaitingPayout)}</TableCell>
                      <TableCell className="text-right text-muted-foreground tabular-nums">{DATE.format(new Date(balance.lastSaleAt))}</TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          )}

          {report.total > 0 ? <PaginationBar page={page} size={PAGE_SIZE} total={report.total} onPageChange={setPage} /> : null}
        </>
      ) : null}

      <PayoutDetailSheet businessId={selectedId} onClose={() => setSelectedId(null)} />
    </div>
  );
}
