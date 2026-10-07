"use client";

import Link from "next/link";
import { ArrowRight, ChefHat, PackageCheck, Timer } from "lucide-react";
import { Button } from "@/components/ui/button";
import { DeltaBadge } from "@/components/analytics/delta-badge";
import { RespondCountdown } from "@/components/orders/respond-countdown";
import { deltaBetween, formatFranc, formatNumber } from "@/lib/analytics/format";
import type { Day } from "@/lib/analytics/day";
import type { OrderCounts } from "@/lib/orders/order-counts";

type DashboardHeroProps = {
  businessName: string;
  counts: OrderCounts | undefined;
  earliestRespondBy: string | null;
  today: Day | undefined;
  yesterday: Day | undefined;
  canSeeOrders: boolean;
  canSeeSales: boolean;
};

function greeting(now: Date): string {
  const hour = now.getUTCHours();
  if (hour < 12) return "Good morning";
  if (hour < 18) return "Good afternoon";
  return "Good evening";
}

function LiveStat({ icon: Icon, label, value }: { icon: typeof Timer; label: string; value: number }) {
  return (
    <li className="flex items-center gap-3 rounded-xl bg-primary-foreground/10 px-4 py-3">
      <Icon className="size-5 shrink-0 opacity-80" aria-hidden />
      <div>
        <p className="text-2xl leading-none font-semibold tabular-nums">{formatNumber(value)}</p>
        <p className="mt-1 text-xs opacity-80">{label}</p>
      </div>
    </li>
  );
}

export function DashboardHero({
  businessName,
  counts,
  earliestRespondBy,
  today,
  yesterday,
  canSeeOrders,
  canSeeSales,
}: DashboardHeroProps) {
  const waiting = counts?.PLACED ?? 0;
  const headline =
    !canSeeOrders || counts === undefined
      ? `${greeting(new Date())}, ${businessName}`
      : waiting === 0
        ? "You are all caught up"
        : waiting === 1
          ? "1 new order is waiting for you"
          : `${waiting} new orders are waiting for you`;

  return (
    <section className="relative overflow-hidden rounded-2xl bg-primary p-6 text-primary-foreground md:p-8" aria-label="Today">
      <div
        aria-hidden
        className="pointer-events-none absolute -top-24 -right-16 size-80 rounded-full bg-primary-foreground/5"
      />
      <div
        aria-hidden
        className="pointer-events-none absolute -right-4 -bottom-32 size-72 rounded-full bg-primary-foreground/5"
      />
      <div className="relative grid gap-6 lg:grid-cols-5">
        <div className="flex flex-col justify-between gap-6 lg:col-span-3">
          <div className="space-y-3">
            <p className="text-sm opacity-80">
              {canSeeOrders && counts ? `${greeting(new Date())}, ${businessName}` : businessName}
            </p>
            <h1 className="text-3xl leading-tight font-semibold tracking-tight md:text-4xl">{headline}</h1>
            {waiting > 0 && earliestRespondBy ? (
              <p className="flex items-center gap-1.5 text-sm opacity-90">
                <Timer className="size-4" aria-hidden />
                <span className="[&_span]:text-primary-foreground/90">
                  <RespondCountdown respondBy={earliestRespondBy} />
                </span>
              </p>
            ) : null}
          </div>
          {canSeeOrders ? (
            <div>
              <Button asChild variant="secondary" size="lg">
                <Link href="/orders/active">
                  {waiting > 0 ? "Answer orders" : "See active orders"}
                  <ArrowRight className="size-4" aria-hidden />
                </Link>
              </Button>
            </div>
          ) : null}
        </div>

        <div className="flex flex-col gap-3 lg:col-span-2">
          {canSeeSales && today ? (
            <div className="rounded-xl bg-primary-foreground/10 p-4">
              <div className="flex items-center justify-between gap-2">
                <p className="text-sm opacity-80">Sales today</p>
                <DeltaBadge
                  delta={deltaBetween(today.foodSales, yesterday?.foodSales ?? 0)}
                  className="bg-primary-foreground/15 text-primary-foreground"
                />
              </div>
              <p className="mt-1 text-3xl leading-none font-semibold tracking-tight tabular-nums">{formatFranc(today.foodSales)}</p>
              <p className="mt-2 text-xs opacity-80">
                {formatNumber(today.orders)} {today.orders === 1 ? "order" : "orders"} today
                {yesterday ? ` · ${formatFranc(yesterday.foodSales)} yesterday` : ""}
              </p>
            </div>
          ) : null}
          {canSeeOrders && counts ? (
            <ul className="grid grid-cols-3 gap-3">
              <LiveStat icon={Timer} label="New" value={counts.PLACED} />
              <LiveStat icon={ChefHat} label="In the kitchen" value={counts.ACCEPTED + counts.PREPARING} />
              <LiveStat icon={PackageCheck} label="Ready" value={counts.READY_FOR_PICKUP} />
            </ul>
          ) : null}
        </div>
      </div>
    </section>
  );
}
