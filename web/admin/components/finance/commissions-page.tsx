"use client";

import { useState } from "react";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ChartCard } from "@/components/analytics/chart-card";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber } from "@/lib/analytics/format";
import { useCommissions } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period";
import { sparkValues } from "@/lib/analytics/series";
import { platformEarnings } from "@/lib/analytics/types";

export function CommissionsPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const query = useCommissions(period);
  const report = query.data;
  const restaurants = report
    ? [...report.businesses].sort((a, b) => platformEarnings(b) - platformEarnings(a))
    : [];
  const earned = report ? platformEarnings(report.current) : 0;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Commissions"
        description="What Amansi earns on each paid order: a flat service fee paid by the customer, and a fixed fee kept from the driver."
        action={<PeriodPicker period={period} onChange={setPeriod} />}
      />

      {query.isLoading ? <ReportLoading /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Platform earnings"
              value={formatFranc(earned)}
              delta={deltaBetween(earned, platformEarnings(report.previous))}
              trend={sparkValues(report.daily, (day) => day.serviceFees + day.driverFees)}
              caption={`${formatFranc(platformEarnings(report.previous))} in the period before`}
            />
            <KpiTile
              label="Service fees"
              value={formatFranc(report.current.serviceFees)}
              delta={deltaBetween(report.current.serviceFees, report.previous.serviceFees)}
              caption="Paid by customers, the same for every order"
            />
            <KpiTile
              label="Driver fees"
              value={formatFranc(report.current.driverFees)}
              delta={deltaBetween(report.current.driverFees, report.previous.driverFees)}
              caption="Kept from drivers, the same for every order"
            />
            <KpiTile
              label="Orders charged"
              value={formatNumber(report.current.orders)}
              delta={deltaBetween(report.current.orders, report.previous.orders)}
              caption="Paid orders that were not cancelled"
            />
          </div>

          <ChartCard
            title="Platform earnings by day"
            description="Earned on the day the customer pays, for every day of the period."
          >
            <TrendChart
              points={report.daily.map((day) => ({ date: day.date, value: day.serviceFees + day.driverFees }))}
              valueLabel="Platform earnings"
              formatValue={formatFranc}
              formatAxis={formatAxisFranc}
            />
          </ChartCard>

          <ChartCard title="By restaurant" description="Which restaurants generate the earnings.">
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
                      <TableHead className="text-right">Driver fees</TableHead>
                      <TableHead className="text-right">Earned</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {restaurants.map((restaurant) => (
                      <TableRow key={restaurant.id}>
                        <TableCell className="font-medium">{restaurant.name}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatNumber(restaurant.orders)}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatFranc(restaurant.foodSales)}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatFranc(restaurant.serviceFees)}</TableCell>
                        <TableCell className="text-right tabular-nums">{formatFranc(restaurant.driverFees)}</TableCell>
                        <TableCell className="text-right font-medium tabular-nums">
                          {formatFranc(platformEarnings(restaurant))}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </div>
            )}
          </ChartCard>

          <p className="text-xs text-muted-foreground">
            Delivery fees collected in this period: {formatFranc(report.current.deliveryFees)}. They are paid by customers and are not counted as platform earnings.
          </p>
        </>
      ) : null}
    </div>
  );
}
