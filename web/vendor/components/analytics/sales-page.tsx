"use client";

import { useState } from "react";
import { Store } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { EmptyState } from "@/components/feedback/empty-state";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { HourHeatmap } from "@/components/analytics/hour-heatmap";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber, formatOrders, formatPercent } from "@/lib/analytics/format";
import { useSalesWithPrevious } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { busiestInsight, sparkValues, trendPoints } from "@/lib/analytics/series";

type Metric = "sales" | "orders";

export function SalesPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const [metric, setMetric] = useState<Metric>("sales");
  const { current, previous } = useSalesWithPrevious(period);
  const report = current.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Sales"
        description="What your restaurant sold, how it compares with the period before, and when your customers order."
        action={<PeriodPicker period={period} onChange={setPeriod} />}
      />

      {current.isLoading ? <ReportLoading /> : null}
      {current.isError ? <ReportError error={current.error} onRetry={() => void current.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Food sales"
              value={formatFranc(report.current.foodSales)}
              delta={deltaBetween(report.current.foodSales, report.previous.foodSales)}
              trend={sparkValues(report.daily, (day) => day.foodSales)}
              caption={`${formatFranc(report.previous.foodSales)} in the period before`}
            />
            <KpiTile
              label="Orders"
              value={formatNumber(report.current.orders)}
              delta={deltaBetween(report.current.orders, report.previous.orders)}
              trend={sparkValues(report.daily, (day) => day.orders)}
              caption={`${formatNumber(report.previous.orders)} in the period before`}
            />
            <KpiTile
              label="Average order"
              value={formatFranc(report.current.averageOrder)}
              delta={deltaBetween(report.current.averageOrder, report.previous.averageOrder)}
              caption="Food sales per order"
            />
            <KpiTile
              label="Refunded"
              value={formatFranc(report.current.refundedFoodSales)}
              delta={deltaBetween(report.current.refundedFoodSales, report.previous.refundedFoodSales)}
              lowerIsBetter
              caption={
                report.current.grossFoodSales > 0
                  ? `${formatPercent(report.current.refundedFoodSales / report.current.grossFoodSales, 1)} of paid orders were cancelled`
                  : "No paid orders in this period"
              }
            />
          </div>

          <ChartCard
            title={metric === "sales" ? "Food sales over time" : "Orders over time"}
            description="Each day of the period, drawn over the same days of the period before."
            action={
              <div className="flex gap-1 rounded-lg border p-1" role="group" aria-label="Measure">
                <Button size="sm" variant={metric === "sales" ? "default" : "ghost"} aria-pressed={metric === "sales"} onClick={() => setMetric("sales")}>
                  Food sales
                </Button>
                <Button size="sm" variant={metric === "orders" ? "default" : "ghost"} aria-pressed={metric === "orders"} onClick={() => setMetric("orders")}>
                  Orders
                </Button>
              </div>
            }
          >
            <TrendChart
              points={trendPoints(report.daily, previous.data?.daily, (day) => (metric === "sales" ? day.foodSales : day.orders))}
              valueLabel={metric === "sales" ? "Food sales" : "Orders"}
              formatValue={metric === "sales" ? formatFranc : formatNumber}
              formatAxis={metric === "sales" ? formatAxisFranc : formatNumber}
            />
          </ChartCard>

          <ChartCard
            title="Rush hours"
            description={busiestInsight(report.hourly) ?? "Orders by day of the week and hour, in Bamako time."}
          >
            <HourHeatmap cells={report.hourly} />
          </ChartCard>

          <div className="grid gap-4 lg:grid-cols-5">
            <ChartCard title="Best-selling dishes" description="Ranked by food sales." className="lg:col-span-3">
              <BarList
                emptyMessage="No dishes were sold in this period."
                items={report.topProducts.map((product) => ({
                  key: product.name,
                  label: product.name,
                  value: product.foodSales,
                  valueLabel: formatFranc(product.foodSales),
                  detail: `${formatNumber(product.quantity)} sold`,
                }))}
              />
            </ChartCard>
            <ChartCard title="By location" description="Where the sales happened." className="lg:col-span-2">
              {report.locations.length === 0 ? (
                <EmptyState icon={Store} title="No sales yet" description="Sales per location appear here once orders are paid." />
              ) : (
                <BarList
                  emptyMessage="No sales in this period."
                  items={report.locations.map((location) => ({
                    key: location.id,
                    label: location.name,
                    value: location.foodSales,
                    valueLabel: formatFranc(location.foodSales),
                    detail: formatOrders(location.orders),
                  }))}
                />
              )}
            </ChartCard>
          </div>

          <ChartCard title="Delivery and at the table" description="Food sales by the way customers ordered.">
            <BarList
              emptyMessage="No sales in this period."
              items={[
                { key: "delivery", label: "Delivery", sales: report.delivery },
                { key: "table", label: "At the table", sales: report.table },
              ].map(({ key, label, sales }) => ({
                key,
                label,
                value: sales.foodSales,
                valueLabel: formatFranc(sales.foodSales),
                detail: formatOrders(sales.orders),
              }))}
            />
          </ChartCard>

          <Card className="border-dashed bg-transparent p-4 text-sm text-muted-foreground shadow-none">
            Food sales count the dishes of paid orders that were not cancelled or rejected, at the moment they were paid.
            Delivery fees and Naddina&rsquo;s commission are not part of your sales.
          </Card>
        </>
      ) : null}
    </div>
  );
}
