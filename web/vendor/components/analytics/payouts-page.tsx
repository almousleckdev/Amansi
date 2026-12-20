"use client";

import { useState } from "react";
import { Landmark } from "lucide-react";
import { Card } from "@/components/ui/card";
import { EmptyState } from "@/components/feedback/empty-state";
import { ChartCard } from "@/components/analytics/chart-card";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { formatFranc, formatNumber } from "@/lib/analytics/format";
import { useEarnings } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";

export function PayoutsPage() {
  const [period] = useState(() => presetPeriod("7d"));
  const query = useEarnings(period);
  const report = query.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Payouts"
        description="The money Naddina owes your restaurant, and the payouts made to you."
      />

      {query.isLoading ? <ReportLoading tiles={2} /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 lg:grid-cols-3">
            <Card className="gap-4 p-6 lg:col-span-2">
              <div className="space-y-2">
                <p className="text-sm text-muted-foreground">Awaiting payout</p>
                <p className="text-5xl leading-none font-semibold tracking-tight tabular-nums">
                  {formatFranc(report.lifetime.foodSales)}
                </p>
              </div>
              <p className="max-w-lg text-sm text-muted-foreground">
                This is the price of the dishes in every paid order, minus the orders that were refunded. No payout has been made yet.
              </p>
            </Card>
            <Card className="justify-center gap-3 p-6">
              <dl className="space-y-2 text-sm">
                <div className="flex justify-between gap-3">
                  <dt className="text-muted-foreground">Paid orders</dt>
                  <dd className="tabular-nums">{formatNumber(report.lifetime.orders + report.lifetime.refundedOrders)}</dd>
                </div>
                <div className="flex justify-between gap-3">
                  <dt className="text-muted-foreground">Gross food sales</dt>
                  <dd className="tabular-nums">{formatFranc(report.lifetime.grossFoodSales)}</dd>
                </div>
                <div className="flex justify-between gap-3">
                  <dt className="text-muted-foreground">Refunded</dt>
                  <dd className="tabular-nums">{formatFranc(report.lifetime.refundedFoodSales)}</dd>
                </div>
                <div className="flex justify-between gap-3 border-t pt-2 font-medium">
                  <dt>Paid out so far</dt>
                  <dd className="tabular-nums">{formatFranc(0)}</dd>
                </div>
              </dl>
            </Card>
          </div>

          <ChartCard title="Payout history" description="Each payout that Naddina sends to your restaurant.">
            <EmptyState
              icon={Landmark}
              title="No payouts yet"
              description="Payouts are not active yet. Your balance above keeps growing with every paid order."
            />
          </ChartCard>
        </>
      ) : null}
    </div>
  );
}
