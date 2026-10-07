import type { Subscription } from "./subscription";
import type { SubscriptionPayment } from "./subscription-payment";

export type SubscriptionDetail = {
  subscription: Subscription;
  payments: SubscriptionPayment[];
};
