import type { PayoutOrder } from "./payout-order";

export type PayoutOrdersPage = {
  currency: string;
  items: PayoutOrder[];
  page: number;
  size: number;
  total: number;
};
