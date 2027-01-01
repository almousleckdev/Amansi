import type { GiftRule } from "./gift-rule";

export type CouponGiftOverview = {
  month: string;
  monthlyBudget: number;
  committed: number;
  left: number;
  couponsGiven: number;
  couponsUsed: number;
  amountUsed: number;
  rules: GiftRule[];
};
