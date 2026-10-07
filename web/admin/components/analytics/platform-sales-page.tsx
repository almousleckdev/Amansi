"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { HourHeatmap } from "@/components/analytics/hour-heatmap";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber, formatPercent } from "@/lib/analytics/format";
import { usePlatformSalesWithPrevious } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { busiestInsight, sparkValues, trendPoints } from "@/lib/analytics/series";

type Metric = "sales" | "orders";

export function PlatformSalesPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const [metric, setMetric] = useState<Metric>("sales");
  const { current, previous } = usePlatformSalesWithPrevious(period);
  const report = current.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Sales"
        description="What the restaurants sold: by day, by restaurant, by dish, and by hour of the week."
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
              label="Average food sales per order"
              value={formatFranc(report.current.averageOrder)}
              delta={deltaBetween(report.current.averageOrder, report.previous.averageOrder)}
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

          <div className="grid gap-4 lg:grid-cols-2">
            <ChartCard title="Restaurants" description="Ranked by food sales.">
              <BarList
                emptyMessage="No restaurant had a paid order in this period."
                items={report.businesses.map((business) => ({
                  key: business.id,
                  label: business.name,
                  value: business.foodSales,
                  valueLabel: formatFranc(business.foodSales),
                  detail: `${formatNumber(business.orders)} ${business.orders === 1 ? "order" : "orders"}`,
                }))}
              />
            </ChartCard>
            <ChartCard title="Best-selling dishes" description="Across every restaurant, ranked by food sales.">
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
          </div>
        </>
      ) : null}
    </div>
  );
}
