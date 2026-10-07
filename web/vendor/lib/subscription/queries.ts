import { clientFetch } from "@/lib/api/client";
import type { SubscriptionDetail } from "./subscription-detail";

export const SUBSCRIPTION_KEY = ["subscription"] as const;
export const SUBSCRIPTION_REFETCH_INTERVAL_MS = 5 * 60_000;

export const fetchSubscription = () => clientFetch<SubscriptionDetail>("/api/subscription");
