"use client";

import { useQuery } from "@tanstack/react-query";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ErrorState } from "@/components/feedback/error-state";
import { DetailField } from "@/components/detail/detail-parts";
import { SubscriptionStatusBadge } from "@/components/subscriptions/subscription-status-badge";
import { formatFranc } from "@/lib/analytics/format";
import { formatSubscriptionDate } from "@/lib/subscriptions/presentation";
import { SUBSCRIPTIONS_KEY, fetchSubscription } from "@/lib/subscriptions/queries";
import { ApiError } from "@/types/api-error";

type SubscriptionDetailSheetProps = {
  businessId: string | null;
  onClose: () => void;
};

export function SubscriptionDetailSheet({ businessId, onClose }: SubscriptionDetailSheetProps) {
  const query = useQuery({
    queryKey: [...SUBSCRIPTIONS_KEY, businessId],
    queryFn: () => fetchSubscription(businessId as string),
    enabled: businessId !== null,
  });

  if (businessId === null) return null;
  const detail = query.data;

  return (
    <Sheet open onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-xl">
        <SheetHeader>
          <SheetTitle>{detail ? detail.subscription.businessName : "Subscription"}</SheetTitle>
          <SheetDescription>Monthly subscription and the payments recorded for this restaurant.</SheetDescription>
        </SheetHeader>

        <div className="flex flex-col gap-6 px-4 pb-6">
          {query.isLoading ? <Skeleton className="h-40 w-full rounded-xl" /> : null}
          {query.isError ? (
            <ErrorState message={query.error instanceof ApiError ? query.error.message : undefined} onRetry={() => void query.refetch()} />
          ) : null}

          {detail ? (
            <>
              <div>
                <SubscriptionStatusBadge status={detail.subscription.status} />
              </div>
              <div className="rounded-2xl border bg-card p-4">
                <DetailField label="Monthly fee" value={formatFranc(detail.subscription.monthlyFee)} />
                <DetailField label="Next payment due" value={formatSubscriptionDate(detail.subscription.dueAt)} />
                <DetailField label="Suspended after" value={formatSubscriptionDate(detail.subscription.graceEndsAt)} />
                <DetailField label="Restaurant status" value={detail.subscription.businessStatus} />
              </div>

              <section className="flex flex-col gap-2">
                <h3 className="text-sm font-medium">Payments</h3>
                {detail.payments.length === 0 ? (
                  <p className="text-sm text-muted-foreground">No payment recorded yet.</p>
                ) : (
                  <div className="overflow-hidden rounded-xl border bg-card">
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
      </SheetContent>
    </Sheet>
  );
}
