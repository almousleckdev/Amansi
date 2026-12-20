"use client";

import { useQuery } from "@tanstack/react-query";
import { Card } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ErrorState } from "@/components/feedback/error-state";
import { PageHeader } from "@/components/layout/page-header";
import { SubscriptionNotice } from "@/components/subscription/subscription-notice";
import { formatFranc } from "@/lib/analytics/format";
import { formatSubscriptionDate } from "@/lib/subscription/presentation";
import { SUBSCRIPTION_KEY, SUBSCRIPTION_REFETCH_INTERVAL_MS, fetchSubscription } from "@/lib/subscription/queries";
import { ApiError } from "@/types/api-error";

export function SubscriptionPage() {
  const query = useQuery({
    queryKey: SUBSCRIPTION_KEY,
    queryFn: fetchSubscription,
    refetchInterval: SUBSCRIPTION_REFETCH_INTERVAL_MS,
  });
  const detail = query.data;

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Subscription"
        description="Every restaurant pays a monthly subscription to Naddina. It is separate from your order earnings."
      />

      {query.isLoading ? <Skeleton className="h-40 w-full rounded-2xl" /> : null}
      {query.isError ? (
        <ErrorState message={query.error instanceof ApiError ? query.error.message : undefined} onRetry={() => void query.refetch()} />
      ) : null}

      {detail ? (
        <>
          <SubscriptionNotice />

          <div className="grid gap-4 md:grid-cols-3">
            <Card className="gap-1 p-5">
              <p className="text-sm text-muted-foreground">Monthly subscription</p>
              <p className="font-display text-3xl font-semibold tabular-nums">{formatFranc(detail.subscription.monthlyFee)}</p>
            </Card>
            <Card className="gap-1 p-5">
              <p className="text-sm text-muted-foreground">Next payment due</p>
              <p className="font-display text-2xl font-semibold">{formatSubscriptionDate(detail.subscription.dueAt)}</p>
            </Card>
            <Card className="gap-1 p-5">
              <p className="text-sm text-muted-foreground">Suspended if unpaid after</p>
              <p className="font-display text-2xl font-semibold">{formatSubscriptionDate(detail.subscription.graceEndsAt)}</p>
              <p className="text-xs text-muted-foreground">You have 3 days after the due date to pay.</p>
            </Card>
          </div>

          <p className="max-w-prose text-sm text-muted-foreground">
            To pay, contact Naddina. Once your payment is recorded your next due date moves forward and, if your restaurant was
            suspended for an unpaid subscription, it is reactivated straight away.
          </p>

          <section className="flex flex-col gap-2">
            <h2 className="font-display text-lg font-semibold">Payments</h2>
            {detail.payments.length === 0 ? (
              <p className="text-sm text-muted-foreground">No payment has been recorded yet.</p>
            ) : (
              <div className="overflow-hidden rounded-2xl border bg-card">
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Received</TableHead>
                      <TableHead>Covers</TableHead>
                      <TableHead>Reference</TableHead>
                      <TableHead className="text-right">Amount</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {detail.payments.map((payment) => (
                      <TableRow key={payment.id}>
                        <TableCell>{formatSubscriptionDate(payment.paidAt)}</TableCell>
                        <TableCell className="text-muted-foreground">
                          {formatSubscriptionDate(payment.periodStart)} to {formatSubscriptionDate(payment.periodEnd)}
                        </TableCell>
                        <TableCell className="font-mono text-xs">{payment.reference}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatFranc(payment.amount)}</TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </div>
            )}
          </section>
        </>
      ) : null}
    </div>
  );
}
