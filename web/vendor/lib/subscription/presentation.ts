import type { Subscription } from "./subscription";
import type { SubscriptionNotice } from "./subscription-notice";

const DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "long", year: "numeric", timeZone: "UTC" });

const DAY_MS = 24 * 60 * 60 * 1000;

export const REMINDER_DAYS = 7;

export function formatSubscriptionDate(iso: string): string {
  return DATE.format(new Date(iso));
}

export function daysUntil(iso: string, now: number): number {
  return Math.ceil((new Date(iso).getTime() - now) / DAY_MS);
}

export function subscriptionNotice(subscription: Subscription, now: number): SubscriptionNotice | null {
  const fee = new Intl.NumberFormat("fr-FR").format(subscription.monthlyFee).replace(/[  ]/g, " ");
  if (subscription.status === "LAPSED") {
    return {
      tone: "suspended",
      title: "Your subscription is unpaid",
      message: `Your restaurant is hidden from customers and cannot take orders. Pay ${fee} FCFA to Naddina and it is reactivated as soon as the payment is recorded.`,
    };
  }
  if (subscription.status === "GRACE") {
    return {
      tone: "warning",
      title: "Your subscription payment is overdue",
      message: `Pay ${fee} FCFA before ${formatSubscriptionDate(subscription.graceEndsAt)}. After that date your restaurant is suspended automatically.`,
    };
  }
  const days = daysUntil(subscription.dueAt, now);
  if (days <= REMINDER_DAYS) {
    return {
      tone: "reminder",
      title: days <= 1 ? "Your subscription payment is due tomorrow" : `Your subscription payment is due in ${days} days`,
      message: `The monthly subscription is ${fee} FCFA, due on ${formatSubscriptionDate(subscription.dueAt)}.`,
    };
  }
  return null;
}
