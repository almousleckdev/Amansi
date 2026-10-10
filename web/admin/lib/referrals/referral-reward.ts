import type { RewardCouponState } from "./reward-coupon-state";
import type { RewardKind } from "./reward-kind";
import type { RewardSide } from "./reward-side";

export type ReferralReward = {
  id: string;
  referralId: string;
  side: RewardSide;
  code: string | null;
  state: RewardCouponState | null;
  kind: RewardKind | null;
  value: number;
  maxDiscountMinorUnits: number | null;
  minimumOrderMinorUnits: number | null;
  validUntil: string | null;
  issuedAt: string;
};
