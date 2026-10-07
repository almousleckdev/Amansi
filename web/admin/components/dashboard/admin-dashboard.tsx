"use client";

import { useState } from "react";
import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { ArrowRight } from "lucide-react";
import { Button } from "@/components/ui/button";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PipelineStrip } from "@/components/analytics/pipeline-strip";
import { ReportError } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { AdminHero } from "@/components/dashboard/admin-hero";
import { LatestOrders } from "@/components/dashboard/latest-orders";
import { useAuth } from "@/components/providers/auth-provider";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber } from "@/lib/analytics/format";
import { REPORTS_KEY, useOverviewWithPrevious } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { REPORT_REFETCH_INTERVAL_MS, fetchTransactions } from "@/lib/analytics/queries";
import { sparkValues, trendPoints } from "@/lib/analytics/series";
import { platformEarnings } from "@/lib/analytics/types";

const TOP_RESTAURANTS = 5;

export function AdminDashboard() {
  const { profile, can } = useAuth();
  const canSeeAnalytics = can("ANALYTICS_READ");
  const canSeeFinance = can("FINANCE_READ");
  const canSeeOrders = can("ORDER_READ");
  const [period] = useState(() => presetPeriod("7d"));

  const { current, previous } = useOverviewWithPrevious(period, canSeeAnalytics);
  const refunds = useQuery({
    queryKey: [...REPORTS_KEY, "dashboard-refunds"],
    queryFn: () => fetchTransactions({ period, statuses: ["REFUND_FAILED"], page: 0, size: 1 }),
    enabled: canSeeFinance,
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
  });

  const report = current.data;
  const today = report?.daily.at(-1);
  const yesterday = report?.daily.at(-2);

  return (
    <div className="flex flex-1 flex-col gap-6">
      <AdminHero
        username={profile.username}
        today={today}
        yesterday={yesterday}
        activeBusinesses={report?.activeBusinesses}
        waitingForRestaurant={report?.pipeline.PLACED}
        failedRefunds={refunds.data?.totals.refundsFailed}
      />

      {canSeeAnalytics && current.isError ? <ReportError error={current.error} onRetry={() => void current.refetch()} /> : null}

      {report ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Order value, 7 days"
              value={formatFranc(report.current.total)}
              delta={deltaBetween(report.current.total, report.previous.total)}
              trend={sparkValues(report.daily, (day) => day.total)}
              caption="What customers paid, fees included"
            />
            <KpiTile
              label="Platform earnings, 7 days"
              value={formatFranc(platformEarnings(report.current))}
              delta={deltaBetween(platformEarnings(report.current), platformEarnings(report.previous))}
              trend={sparkValues(report.daily, (day) => day.serviceFees + day.driverFees)}
              caption="Commission and any driver fees"
            />
            <KpiTile
              label="Orders, 7 days"
              value={formatNumber(report.current.orders)}
              delta={deltaBetween(report.current.orders, report.previous.orders)}
              trend={sparkValues(report.daily, (day) => day.orders)}
            />
            <KpiTile
              label="New customers, 7 days"
              value={formatNumber(report.customers.newCustomers)}
              delta={deltaBetween(report.customers.newCustomers, report.previousCustomers.newCustomers)}
              caption={`${formatNumber(report.customers.returning)} returning`}
            />
          </div>

          <div className="grid gap-4 lg:grid-cols-12">
            <ChartCard
              title="Order value this week"
              description="The last 7 days, drawn over the 7 days before."
              className="lg:col-span-8"
              action={
                <Button asChild variant="ghost" size="sm">
                  <Link href="/analytics/overview">
                    Overview <ArrowRight className="size-4" aria-hidden />
                  </Link>
                </Button>
              }
            >
              <TrendChart
                points={trendPoints(report.daily, previous.data?.daily, (day) => day.total)}
                valueLabel="Order value"
                formatValue={formatFranc}
                formatAxis={formatAxisFranc}
                height={300}
              />
            </ChartCard>
            <ChartCard title="Top restaurants this week" description="Ranked by food sales." className="lg:col-span-4">
              <BarList
                emptyMessage="No restaurant had a paid order this week."
                items={report.topBusinesses.slice(0, TOP_RESTAURANTS).map((business) => ({
                  key: business.id,
                  label: business.name,
                  value: business.foodSales,
                  valueLabel: formatFranc(business.foodSales),
                  detail: `${formatNumber(business.orders)} ${business.orders === 1 ? "order" : "orders"}`,
                }))}
              />
            </ChartCard>
          </div>

          <ChartCard title="Orders in progress right now" description="Where every unfinished order is at this moment.">
            <PipelineStrip pipeline={report.pipeline} />
          </ChartCard>
        </>
      ) : null}

      {canSeeOrders ? <LatestOrders /> : null}
    </div>
  );
}
