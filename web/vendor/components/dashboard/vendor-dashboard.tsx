"use client";

import { useState } from "react";
import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { ArrowRight } from "lucide-react";
import { Button } from "@/components/ui/button";
import { BarList } from "@/components/analytics/bar-list";
import { ChartCard } from "@/components/analytics/chart-card";
import { HourHeatmap } from "@/components/analytics/hour-heatmap";
import { KpiTile } from "@/components/analytics/kpi-tile";
import { ReportError } from "@/components/analytics/report-state";
import { TrendChart } from "@/components/analytics/trend-chart";
import { DashboardHero } from "@/components/dashboard/dashboard-hero";
import { OrdersToAnswer } from "@/components/dashboard/orders-to-answer";
import { RecentOrders } from "@/components/dashboard/recent-orders";
import { SubscriptionNotice } from "@/components/subscription/subscription-notice";
import { OrderDetailSheet } from "@/components/orders/order-detail-sheet";
import { useAuth } from "@/components/providers/auth-provider";
import { deltaBetween, formatAxisFranc, formatFranc, formatNumber } from "@/lib/analytics/format";
import { useCustomers, useSalesWithPrevious } from "@/lib/analytics/hooks";
import { presetPeriod } from "@/lib/analytics/period-dates";
import { busiestInsight, sparkValues, trendPoints } from "@/lib/analytics/series";
import { ORDERS_KEY, ORDERS_REFETCH_INTERVAL_MS, ORDER_COUNTS_KEY, fetchOrderCounts, fetchOrders } from "@/lib/orders/queries";

const TOP_DISHES = 5;

export function VendorDashboard() {
  const { profile, can } = useAuth();
  const canSeeSales = can("FINANCE_READ");
  const canSeeOrders = can("ORDER_READ");
  const [period] = useState(() => presetPeriod("7d"));
  const [selectedOrderId, setSelectedOrderId] = useState<string | null>(null);

  const { current, previous } = useSalesWithPrevious(period, canSeeSales);
  const customers = useCustomers(period, canSeeSales);
  const counts = useQuery({
    queryKey: ORDER_COUNTS_KEY,
    queryFn: fetchOrderCounts,
    enabled: canSeeOrders,
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
  });
  const waiting = useQuery({
    queryKey: [...ORDERS_KEY, "dashboard-waiting"],
    queryFn: () => fetchOrders({ statuses: ["PLACED"], sort: "oldest", page: 0, size: 5 }),
    enabled: canSeeOrders,
    refetchInterval: ORDERS_REFETCH_INTERVAL_MS,
  });

  const sales = canSeeSales ? current.data : undefined;
  const daily = sales?.daily ?? [];
  const today = daily.at(-1);
  const yesterday = daily.at(-2);
  const earliestRespondBy = waiting.data?.items[0]?.respondBy ?? null;

  return (
    <div className="flex flex-1 flex-col gap-6">
      <DashboardHero
        businessName={profile.businessDisplayName}
        counts={counts.data}
        earliestRespondBy={earliestRespondBy}
        today={today}
        yesterday={yesterday}
        canSeeOrders={canSeeOrders}
        canSeeSales={canSeeSales}
      />

      {canSeeSales ? <SubscriptionNotice /> : null}

      {canSeeSales && current.isError ? <ReportError error={current.error} onRetry={() => void current.refetch()} /> : null}

      {sales ? (
        <>
          <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <KpiTile
              label="Food sales, 7 days"
              value={formatFranc(sales.current.foodSales)}
              delta={deltaBetween(sales.current.foodSales, sales.previous.foodSales)}
              trend={sparkValues(sales.daily, (day) => day.foodSales)}
            />
            <KpiTile
              label="Orders, 7 days"
              value={formatNumber(sales.current.orders)}
              delta={deltaBetween(sales.current.orders, sales.previous.orders)}
              trend={sparkValues(sales.daily, (day) => day.orders)}
            />
            <KpiTile
              label="Average order"
              value={formatFranc(sales.current.averageOrder)}
              delta={deltaBetween(sales.current.averageOrder, sales.previous.averageOrder)}
              caption="Food sales per order"
            />
            <KpiTile
              label="New customers, 7 days"
              value={customers.data ? formatNumber(customers.data.current.newCustomers) : "—"}
              delta={customers.data ? deltaBetween(customers.data.current.newCustomers, customers.data.previous.newCustomers) : null}
              caption={customers.data ? `${formatNumber(customers.data.current.returning)} returning` : undefined}
            />
          </div>

          <div className="grid gap-4 lg:grid-cols-12">
            <ChartCard
              title="Sales this week"
              description="The last 7 days, drawn over the 7 days before."
              className="lg:col-span-8"
              action={
                <Button asChild variant="ghost" size="sm">
                  <Link href="/analytics/sales">
                    All sales <ArrowRight className="size-4" aria-hidden />
                  </Link>
                </Button>
              }
            >
              <TrendChart
                points={trendPoints(sales.daily, previous.data?.daily, (day) => day.foodSales)}
                valueLabel="Food sales"
                formatValue={formatFranc}
                formatAxis={formatAxisFranc}
                height={300}
              />
            </ChartCard>
            <ChartCard title="Best sellers this week" description="Ranked by food sales." className="lg:col-span-4">
              <BarList
                emptyMessage="No dishes were sold this week."
                items={sales.topProducts.slice(0, TOP_DISHES).map((product) => ({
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

      <div className="grid gap-4 lg:grid-cols-12">
        {canSeeSales && sales ? (
          <ChartCard
            title="Rush hours"
            description={busiestInsight(sales.hourly) ?? "Orders by day of the week and hour, in Bamako time."}
            className="lg:col-span-8"
          >
            <HourHeatmap cells={sales.hourly} />
          </ChartCard>
        ) : null}
        {canSeeOrders ? (
          <OrdersToAnswer orders={waiting.data?.items} loading={waiting.isLoading} onSelect={setSelectedOrderId} />
        ) : null}
      </div>

      {canSeeOrders ? <RecentOrders onSelect={setSelectedOrderId} /> : null}

      <OrderDetailSheet orderId={selectedOrderId} onClose={() => setSelectedOrderId(null)} />
    </div>
  );
}
