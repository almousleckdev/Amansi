import { Badge } from "@/components/ui/badge";
import { SUBSCRIPTION_STATUS_LABELS, subscriptionStatusVariant } from "@/lib/subscriptions/presentation";
import type { SubscriptionStatus } from "@/lib/subscriptions/subscription-status";

export function SubscriptionStatusBadge({ status }: { status: SubscriptionStatus }) {
  return <Badge variant={subscriptionStatusVariant(status)}>{SUBSCRIPTION_STATUS_LABELS[status]}</Badge>;
}
