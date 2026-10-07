"use client";

import { useState } from "react";
import { Users } from "lucide-react";
import { EmptyState } from "@/components/feedback/empty-state";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { CompositionBar } from "@/components/analytics/composition-bar";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { PeriodPicker } from "@/components/analytics/period-picker";
import { ReportHeader } from "@/components/analytics/report-header";
import { ReportError, ReportLoading } from "@/components/analytics/report-state";
import { StackedDaysChart } from "@/components/analytics/stacked-days-chart";
import { deltaBetween, formatDecimal, formatNumber, formatPercent } from "@/lib/analytics/format";
import { useCustomers } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";

const FREQUENCY_TITLES: Record<string, string> = {
  "1": "Ordered once",
  "2": "Ordered twice",
  "3-4": "Ordered 3 to 4 times",
  "5+": "Ordered 5 times or more",
};

export function CustomersPage() {
  const [period, setPeriod] = useState(() => presetPeriod("30d"));
  const query = useCustomers(period);
  const report = query.data;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <ReportHeader
        title="Customers"
        description="Who orders from you, how many come back, and how often. Customers are counted, never named."
        action={<PeriodPicker period={period} onChange={setPeriod} />}
      />

      {query.isLoading ? <ReportLoading /> : null}
      {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

      {report && report.current.unique === 0 ? (
        <EmptyState
          icon={Users}
          title="No customers in this period"
          description="Customers appear here once they pay for an order. Try a longer period."
        />
      ) : null}

      {report && report.current.unique > 0 ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Customers"
              value={formatNumber(report.current.unique)}
              delta={deltaBetween(report.current.unique, report.previous.unique)}
              caption={`${formatNumber(report.previous.unique)} in the period before`}
            />
            <KpiTile
              label="New customers"
              value={formatNumber(report.current.newCustomers)}
              delta={deltaBetween(report.current.newCustomers, report.previous.newCustomers)}
              caption="Their first paid order with you"
            />
            <KpiTile
              label="Returning customers"
              value={formatNumber(report.current.returning)}
              delta={deltaBetween(report.current.returning, report.previous.returning)}
              caption={`${formatPercent(report.current.returning / report.current.unique)} of your customers`}
            />
            <KpiTile
              label="Orders per customer"
              value={formatDecimal(report.ordersPerCustomer, 1)}
              delta={deltaBetween(report.ordersPerCustomer, report.previousOrdersPerCustomer)}
              caption={`${formatNumber(report.orders)} orders in total`}
            />
          </div>

          <ChartCard title="Customers by day" description="Customers who paid for an order each day, new or returning.">
            <StackedDaysChart days={report.daily} />
          </ChartCard>

          <div className="grid gap-4 lg:grid-cols-2">
            <ChartCard title="New or returning" description="Whether customers had ordered from you before this period.">
              <CompositionBar
                emptyMessage="No customers in this period."
                segments={[
                  {
                    key: "new",
                    label: "New customers",
                    value: report.current.newCustomers,
                    valueLabel: formatNumber(report.current.newCustomers),
                    color: "var(--viz-1)",
                  },
                  {
                    key: "returning",
                    label: "Returning customers",
                    value: report.current.returning,
                    valueLabel: formatNumber(report.current.returning),
                    color: "var(--viz-2)",
                  },
                ]}
              />
            </ChartCard>
            <ChartCard title="How often they order" description="Customers by number of paid orders in this period.">
              <BarList
                emptyMessage="No customers in this period."
                items={report.frequency.map((bucket) => ({
                  key: bucket.label,
                  label: FREQUENCY_TITLES[bucket.label] ?? bucket.label,
                  value: bucket.customers,
                  valueLabel: `${formatNumber(bucket.customers)} ${bucket.customers === 1 ? "customer" : "customers"}`,
                }))}
              />
            </ChartCard>
          </div>
        </>
      ) : null}
    </div>
  );
}
