import { clientFetch } from "@/lib/api/client";
import { SUBSCRIPTION_PAGE_SIZE } from "./presentation";
import type { SubscriptionDetail } from "./subscription-detail";
import type { SubscriptionPage } from "./subscription-page";
import type { SubscriptionStatus } from "./subscription-status";

export const SUBSCRIPTIONS_KEY = ["subscriptions"] as const;

export type SubscriptionQuery = { status: SubscriptionStatus | "ALL"; search: string; page: number };

export function subscriptionsPath({ status, search, page }: SubscriptionQuery): string {
  const params = new URLSearchParams({ page: String(page), size: String(SUBSCRIPTION_PAGE_SIZE) });
  if (status !== "ALL") params.set("status", status);
  if (search.trim()) params.set("search", search.trim());
  return `/api/subscriptions?${params.toString()}`;
}

export const fetchSubscriptions = (query: SubscriptionQuery) => clientFetch<SubscriptionPage>(subscriptionsPath(query));

export const fetchSubscription = (businessId: string) =>
  clientFetch<SubscriptionDetail>(`/api/subscriptions/${encodeURIComponent(businessId)}`);

export const recordSubscriptionPayment = (businessId: string, months: number, reference: string, requestId: string) =>
  clientFetch<SubscriptionDetail>(`/api/subscriptions/${encodeURIComponent(businessId)}/payments`, {
    method: "POST",
    body: { months, reference, requestId },
  });
