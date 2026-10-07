import type { SubscriptionStatus } from "./subscription-status";

export const SUBSCRIPTION_PAGE_SIZE = 20;

export const SUBSCRIPTION_STATUS_LABELS: Record<SubscriptionStatus, string> = {
  CURRENT: "Up to date",
  GRACE: "In grace period",
  LAPSED: "Unpaid, suspended",
};

export const SUBSCRIPTION_STATUS_OPTIONS: { value: SubscriptionStatus; label: string }[] = (
  ["LAPSED", "GRACE", "CURRENT"] as SubscriptionStatus[]
).map((value) => ({ value, label: SUBSCRIPTION_STATUS_LABELS[value] }));

export function subscriptionStatusVariant(status: SubscriptionStatus): "default" | "secondary" | "destructive" {
  switch (status) {
    case "CURRENT":
      return "default";
    case "GRACE":
      return "secondary";
    case "LAPSED":
      return "destructive";
  }
}

const DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" });

export function formatSubscriptionDate(iso: string): string {
  return DATE.format(new Date(iso));
}
