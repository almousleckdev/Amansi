import type { SubscriptionStatus } from "./subscription-status";

export type Subscription = {
  businessId: string;
  businessName: string;
  businessStatus: string;
  monthlyFee: number;
  currency: string;
  dueAt: string;
  graceEndsAt: string;
  status: SubscriptionStatus;
  suspendedForNonPayment: boolean;
  lastPaymentAt: string | null;
};
