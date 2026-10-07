import type { Balance } from "./balance";

export type BalancesPage = {
  currency: string;
  items: Balance[];
  page: number;
  size: number;
  total: number;
  awaitingPayoutTotal: number;
};
