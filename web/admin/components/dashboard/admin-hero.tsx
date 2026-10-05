import Link from "next/link";
import { ArrowRight, CircleCheck, Store, TriangleAlert, Timer } from "lucide-react";
import { DeltaBadge } from "@/components/analytics/delta-badge";
import { deltaBetween, formatFranc, formatNumber } from "@/lib/analytics/format";
import type { Day } from "@/lib/analytics/types";

type AdminHeroProps = {
  username: string;
  today: Day | undefined;
  yesterday: Day | undefined;
  activeBusinesses: number | undefined;
  waitingForRestaurant: number | undefined;
  failedRefunds: number | undefined;
};

function greeting(now: Date): string {
  const hour = now.getUTCHours();
  if (hour < 12) return "Good morning";
  if (hour < 18) return "Good afternoon";
  return "Good evening";
}

type Alert = { key: string; icon: typeof Timer; text: string; href: string };

export function attentionItems(waitingForRestaurant: number | undefined, failedRefunds: number | undefined): Alert[] {
  const items: Alert[] = [];
  if (waitingForRestaurant !== undefined && waitingForRestaurant > 0) {
    items.push({
      key: "waiting",
      icon: Timer,
      text: `${formatNumber(waitingForRestaurant)} paid ${waitingForRestaurant === 1 ? "order is" : "orders are"} waiting for a restaurant`,
      href: "/orders",
    });
  }
  if (failedRefunds !== undefined && failedRefunds > 0) {
    items.push({
      key: "refunds",
      icon: TriangleAlert,
      text:
        failedRefunds === 1
          ? "1 refund has failed and needs a retry"
          : `${formatNumber(failedRefunds)} refunds have failed and need a retry`,
      href: "/finance/refunds",
    });
  }
  return items;
}

export function AdminHero({ username, today, yesterday, activeBusinesses, waitingForRestaurant, failedRefunds }: AdminHeroProps) {
  const alerts = attentionItems(waitingForRestaurant, failedRefunds);
  return (
    <section className="relative overflow-hidden rounded-2xl bg-primary p-6 text-primary-foreground md:p-8" aria-label="Today">
      <div aria-hidden className="pointer-events-none absolute -top-24 -right-16 size-80 rounded-full bg-primary-foreground/5" />
      <div aria-hidden className="pointer-events-none absolute -right-4 -bottom-32 size-72 rounded-full bg-primary-foreground/5" />
      <div className="relative grid gap-6 lg:grid-cols-5">
        <div className="flex flex-col justify-between gap-6 lg:col-span-3">
          <div className="space-y-3">
            <p className="text-sm opacity-80">
              {greeting(new Date())}, {username}
            </p>
            <h1 className="text-3xl leading-tight font-semibold tracking-tight md:text-4xl">
              {today ? `${formatFranc(today.total)} ordered today` : "The marketplace today"}
            </h1>
            {today ? (
              <p className="flex flex-wrap items-center gap-2 text-sm opacity-90">
                <span>
                  {formatNumber(today.orders)} {today.orders === 1 ? "order" : "orders"}
                </span>
                {yesterday ? (
                  <>
                    <span aria-hidden>·</span>
                    <span>{formatFranc(yesterday.total)} yesterday</span>
                    <DeltaBadge
                      delta={deltaBetween(today.total, yesterday.total)}
                      className="bg-primary-foreground/15 text-primary-foreground"
                    />
                  </>
                ) : null}
              </p>
            ) : null}
          </div>
          {activeBusinesses !== undefined ? (
            <p className="flex items-center gap-2 text-sm opacity-90">
              <Store className="size-4" aria-hidden />
              {formatNumber(activeBusinesses)} {activeBusinesses === 1 ? "restaurant" : "restaurants"} sold something this week
            </p>
          ) : null}
        </div>

        <div className="flex flex-col gap-3 lg:col-span-2">
          <p className="text-sm opacity-80">Needs attention</p>
          {alerts.length === 0 ? (
            <div className="flex items-center gap-3 rounded-xl bg-primary-foreground/10 px-4 py-3">
              <CircleCheck className="size-5 shrink-0" aria-hidden />
              <p className="text-sm">Nothing needs attention right now.</p>
            </div>
          ) : (
            <ul className="flex flex-col gap-2">
              {alerts.map((alert) => (
                <li key={alert.key}>
                  <Link
                    href={alert.href}
                    className="flex items-center gap-3 rounded-xl bg-primary-foreground/10 px-4 py-3 text-sm transition-colors hover:bg-primary-foreground/20 focus-visible:ring-2 focus-visible:ring-primary-foreground focus-visible:outline-none"
                  >
                    <alert.icon className="size-5 shrink-0" aria-hidden />
                    <span className="flex-1">{alert.text}</span>
                    <ArrowRight className="size-4 shrink-0" aria-hidden />
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </div>
      </div>
    </section>
  );
}
