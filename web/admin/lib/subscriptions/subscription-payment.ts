export type SubscriptionPayment = {
  id: string;
  months: number;
  amount: number;
  currency: string;
  periodStart: string;
  periodEnd: string;
  paidAt: string;
  reference: string;
};
