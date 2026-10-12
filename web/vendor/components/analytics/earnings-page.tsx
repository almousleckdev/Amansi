"use client";

import { useState } from "react";
import { Card } from "@/components/ui/card";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { CompositionBar } from "@/components/analytics/composition-bar";
import { DeltaBadge } from "@/components/analytics/delta-badge";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber } from "@/lib/analytics/format";
import { useEarnings } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { sparkValues } from "@/lib/analytics/series";

export function EarningsPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const query = useEarnings(period);
  const report = query.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Earnings"
        description="What your dishes earned, after the orders that were cancelled and refunded."
        action={<PeriodPicker period={period} onChange={setPeriod} />}
      />

      {query.isLoading ? <ReportLoading /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 lg:grid-cols-3">
            <Card className="gap-5 p-6 lg:col-span-2">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div className="space-y-2">
                  <p className="text-sm text-muted-foreground">Net earnings in this period</p>
                  <p className="text-5xl leading-none font-semibold tracking-tight tabular-nums">
                    {formatFranc(report.current.foodSales)}
                  </p>
                </div>
                <DeltaBadge delta={deltaBetween(report.current.foodSales, report.previous.foodSales)} className="text-sm" />
              </div>
              <CompositionBar
                emptyMessage="No paid orders in this period."
                segments={[
                  {
                    key: "net",
                    label: "Kept after refunds",
                    value: report.current.foodSales,
                    valueLabel: formatFranc(report.current.foodSales),
                    color: "var(--viz-1)",
                  },
                  {
                    key: "refunded",
                    label: "Refunded to customers",
                    value: report.current.refundedFoodSales,
                    valueLabel: formatFranc(report.current.refundedFoodSales),
                    color: "var(--viz-negative)",
                  },
                ]}
              />
            </Card>
            <Card className="justify-between gap-4 p-6">
              <div className="space-y-2">
                <p className="text-sm text-muted-foreground">Earned since you joined</p>
                <p className="text-3xl leading-none font-semibold tracking-tight tabular-nums">
                  {formatFranc(report.lifetime.foodSales)}
                </p>
              </div>
              <dl className="space-y-1.5 text-sm">
                <div className="flex justify-between gap-3">
                  <dt className="text-muted-foreground">Orders paid</dt>
                  <dd className="tabular-nums">{formatNumber(report.lifetime.orders + report.lifetime.refundedOrders)}</dd>
                </div>
                <div className="flex justify-between gap-3">
                  <dt className="text-muted-foreground">Refunded</dt>
                  <dd className="tabular-nums">{formatFranc(report.lifetime.refundedFoodSales)}</dd>
                </div>
              </dl>
            </Card>
          </div>

          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Gross food sales"
              value={formatFranc(report.current.grossFoodSales)}
              delta={deltaBetween(report.current.grossFoodSales, report.previous.grossFoodSales)}
              caption="Every paid order, before refunds"
            />
            <KpiTile
              label="Refunded"
              value={formatFranc(report.current.refundedFoodSales)}
              delta={deltaBetween(report.current.refundedFoodSales, report.previous.refundedFoodSales)}
              lowerIsBetter
              caption={`${formatNumber(report.current.refundedOrders)} cancelled ${report.current.refundedOrders === 1 ? "order" : "orders"}`}
            />
            <KpiTile
              label="Orders kept"
              value={formatNumber(report.current.orders)}
              delta={deltaBetween(report.current.orders, report.previous.orders)}
              trend={sparkValues(report.daily, (day) => day.orders)}
            />
            <KpiTile
              label="Average per day"
              value={formatFranc(Math.round(report.current.foodSales / report.period.days))}
              caption={`Over ${report.period.days} days`}
            />
          </div>

          <ChartCard title="Net earnings by day" description="After refunds, for every day of the period.">
            <TrendChart
              points={report.daily.map((day) => ({ date: day.date, value: day.foodSales }))}
              valueLabel="Net earnings"
              formatValue={formatFranc}
              formatAxis={formatAxisFranc}
            />
          </ChartCard>

          {report.locations.length > 1 ? (
            <ChartCard title="By location" description="Net earnings per location in this period.">
              <BarList
                emptyMessage="No earnings in this period."
                items={report.locations.map((location) => ({
                  key: location.id,
                  label: location.name,
                  value: location.foodSales,
                  valueLabel: formatFranc(location.foodSales),
                  detail: `${formatNumber(location.orders)} ${location.orders === 1 ? "order" : "orders"}`,
                }))}
              />
            </ChartCard>
          ) : null}

          <Card className="gap-2 border-dashed bg-transparent p-5 text-sm shadow-none">
            <h2 className="text-base font-semibold tracking-tight">How earnings are counted</h2>
            <ul className="list-disc space-y-1 pl-5 text-muted-foreground">
              <li>Earnings are the price of the dishes in paid orders. You keep the full price of every dish.</li>
              <li>Orders that were cancelled or rejected after payment are refunded to the customer and taken out.</li>
              <li>The delivery fee and Naddina&rsquo;s commission are paid by the customer on top. You keep 100% of the price of your dishes.</li>
              <li>An order counts on the day it is paid, not the day it is prepared.</li>
            </ul>
          </Card>
        </>
      ) : null}
    </div>
  );
}
