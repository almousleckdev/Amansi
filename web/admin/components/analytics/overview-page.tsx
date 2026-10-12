"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { CompositionBar } from "@/components/analytics/composition-bar";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { PipelineStrip } from "@/components/analytics/pipeline-strip";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber } from "@/lib/analytics/format";
import { useOverviewWithPrevious } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { sparkValues, trendPoints } from "@/lib/analytics/series";
import { platformEarnings } from "@/lib/analytics/types";
import { type Day } from "@/lib/analytics/day";

type Metric = { id: string; label: string; pick: (day: Day) => number; format: (value: number) => string; axis: (value: number) => string };

const METRICS: Metric[] = [
  { id: "value", label: "Order value", pick: (day) => day.total, format: formatFranc, axis: formatAxisFranc },
  { id: "orders", label: "Orders", pick: (day) => day.orders, format: formatNumber, axis: formatNumber },
  { id: "fees", label: "Platform earnings", pick: (day) => day.serviceFees + day.driverFees, format: formatFranc, axis: formatAxisFranc },
];

export function OverviewPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const [metric, setMetric] = useState(METRICS[0]);
  const { current, previous } = useOverviewWithPrevious(period);
  const report = current.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Overview"
        description="How the marketplace is doing: what customers ordered, what Naddina earned, and where orders are right now."
        action={<PeriodPicker period={period} onChange={setPeriod} />}
      />

      {current.isLoading ? <ReportLoading /> : null}
      {current.isError ? <ReportError error={current.error} onRetry={() => void current.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Order value"
              value={formatFranc(report.current.total)}
              delta={deltaBetween(report.current.total, report.previous.total)}
              trend={sparkValues(report.daily, (day) => day.total)}
              caption="What customers paid, fees included"
            />
            <KpiTile
              label="Platform earnings"
              value={formatFranc(platformEarnings(report.current))}
              delta={deltaBetween(platformEarnings(report.current), platformEarnings(report.previous))}
              trend={sparkValues(report.daily, (day) => day.serviceFees + day.driverFees)}
              caption="Commission and any driver fees, earned when the customer pays"
            />
            <KpiTile
              label="Orders"
              value={formatNumber(report.current.orders)}
              delta={deltaBetween(report.current.orders, report.previous.orders)}
              trend={sparkValues(report.daily, (day) => day.orders)}
              caption="Paid and not cancelled"
            />
            <KpiTile
              label="Average order"
              value={formatFranc(report.current.total === 0 ? 0 : Math.round(report.current.total / Math.max(report.current.orders, 1)))}
              delta={deltaBetween(
                report.current.orders === 0 ? 0 : report.current.total / report.current.orders,
                report.previous.orders === 0 ? 0 : report.previous.total / report.previous.orders,
              )}
              caption="Order value per order"
            />
          </div>

          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Active restaurants"
              value={formatNumber(report.activeBusinesses)}
              delta={deltaBetween(report.activeBusinesses, report.previousActiveBusinesses)}
              caption="With at least one paid order"
            />
            <KpiTile
              label="Customers who ordered"
              value={formatNumber(report.customers.unique)}
              delta={deltaBetween(report.customers.unique, report.previousCustomers.unique)}
            />
            <KpiTile
              label="New customers"
              value={formatNumber(report.customers.newCustomers)}
              delta={deltaBetween(report.customers.newCustomers, report.previousCustomers.newCustomers)}
              caption="Their first paid order on Naddina"
            />
            <KpiTile
              label="Refunded food sales"
              value={formatFranc(report.current.refundedFoodSales)}
              delta={deltaBetween(report.current.refundedFoodSales, report.previous.refundedFoodSales)}
              lowerIsBetter
              caption={`${formatNumber(report.current.refundedOrders)} cancelled ${report.current.refundedOrders === 1 ? "order" : "orders"}`}
            />
          </div>

          <ChartCard
            title={`${metric.label} over time`}
            description="Each day of the period, drawn over the same days of the period before."
            action={
              <div className="flex gap-1 rounded-lg border p-1" role="group" aria-label="Measure">
                {METRICS.map((option) => (
                  <Button
                    key={option.id}
                    size="sm"
                    variant={metric.id === option.id ? "default" : "ghost"}
                    aria-pressed={metric.id === option.id}
                    onClick={() => setMetric(option)}
                  >
                    {option.label}
                  </Button>
                ))}
              </div>
            }
          >
            <TrendChart
              points={trendPoints(report.daily, previous.data?.daily, metric.pick)}
              valueLabel={metric.label}
              formatValue={metric.format}
              formatAxis={metric.axis}
            />
          </ChartCard>

          <ChartCard title="Orders in progress right now" description="Where every unfinished order is at this moment.">
            <PipelineStrip pipeline={report.pipeline} />
          </ChartCard>

          <div className="grid gap-4 lg:grid-cols-5">
            <ChartCard title="Top restaurants" description="Ranked by food sales in this period." className="lg:col-span-3">
              <BarList
                emptyMessage="No restaurant had a paid order in this period."
                items={report.topBusinesses.map((business) => ({
                  key: business.id,
                  label: business.name,
                  value: business.foodSales,
                  valueLabel: formatFranc(business.foodSales),
                  detail: `${formatNumber(business.orders)} ${business.orders === 1 ? "order" : "orders"} · ${formatFranc(business.serviceFees + business.driverFees)} earned by Naddina`,
                }))}
              />
            </ChartCard>
            <ChartCard title="New or returning" description="Whether customers had ordered on Naddina before." className="lg:col-span-2">
              <CompositionBar
                emptyMessage="No customers ordered in this period."
                segments={[
                  {
                    key: "new",
                    label: "New customers",
                    value: report.customers.newCustomers,
                    valueLabel: formatNumber(report.customers.newCustomers),
                    color: "var(--viz-1)",
                  },
                  {
                    key: "returning",
                    label: "Returning customers",
                    value: report.customers.returning,
                    valueLabel: formatNumber(report.customers.returning),
                    color: "var(--viz-2)",
                  },
                ]}
              />
            </ChartCard>
          </div>
        </>
      ) : null}
    </div>
  );
}
