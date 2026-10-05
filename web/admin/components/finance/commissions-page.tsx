"use client";

import { useState } from "react";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ChartCard } from "@/components/analytics/chart-card";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { deltaBetween, formatCompactFranc, formatFranc, formatNumber, formatPercent } from "@/lib/analytics/format";
import { useCommissions } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period";
import { sparkValues } from "@/lib/analytics/series";

function rate(serviceFees: number, foodSales: number): number {
  return foodSales === 0 ? 0 : serviceFees / foodSales;
}

export function CommissionsPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const query = useCommissions(period);
  const report = query.data;
  const restaurants = report ? [...report.businesses].sort((a, b) => b.serviceFees - a.serviceFees) : [];

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Commissions"
        description="What Amansi earns from each order: the service fee paid by the customer on top of the dishes."
        action={<PeriodPicker period={period} onChange={setPeriod} />}
      />

      {query.isLoading ? <ReportLoading /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Service fees earned"
              value={formatFranc(report.current.serviceFees)}
              delta={deltaBetween(report.current.serviceFees, report.previous.serviceFees)}
              trend={sparkValues(report.daily, (day) => day.serviceFees)}
              caption={`${formatFranc(report.previous.serviceFees)} in the period before`}
            />
            <KpiTile
              label="Average service fee rate"
              value={formatPercent(rate(report.current.serviceFees, report.current.foodSales), 1)}
              caption="Service fees divided by food sales"
            />
            <KpiTile
              label="Orders charged"
              value={formatNumber(report.current.orders)}
              delta={deltaBetween(report.current.orders, report.previous.orders)}
              caption="Paid orders that were not cancelled"
            />
            <KpiTile
              label="Delivery fees collected"
              value={formatFranc(report.current.deliveryFees)}
              delta={deltaBetween(report.current.deliveryFees, report.previous.deliveryFees)}
              caption="Paid by customers, not counted as earnings"
            />
          </div>

          <ChartCard title="Service fees by day" description="Fees from orders paid on each day of the period.">
            <TrendChart
              points={report.daily.map((day) => ({ date: day.date, value: day.serviceFees }))}
              valueLabel="Service fees"
              formatValue={formatFranc}
              formatAxis={formatCompactFranc}
            />
          </ChartCard>

          <ChartCard title="By restaurant" description="Which restaurants generate the service fees.">
            {restaurants.length === 0 ? (
              <p className="py-6 text-center text-sm text-muted-foreground">No paid orders in this period.</p>
            ) : (
              <div className="overflow-hidden rounded-xl border">
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Restaurant</TableHead>
                      <TableHead className="text-right">Orders</TableHead>
                      <TableHead className="text-right">Food sales</TableHead>
                      <TableHead className="text-right">Service fees</TableHead>
                      <TableHead className="text-right">Rate</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {restaurants.map((restaurant) => (
                      <TableRow key={restaurant.id}>
                        <TableCell className="font-medium">{restaurant.name}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatNumber(restaurant.orders)}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatFranc(restaurant.foodSales)}</TableCell>
                        <TableCell className="text-right font-medium tabular-nums">{formatFranc(restaurant.serviceFees)}</TableCell>
                        <TableCell className="text-right text-muted-foreground tabular-nums">
                          {formatPercent(rate(restaurant.serviceFees, restaurant.foodSales), 1)}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </div>
            )}
          </ChartCard>
        </>
      ) : null}
    </div>
  );
}
