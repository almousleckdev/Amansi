import type { RewardKind } from "./reward-kind";

export type RewardPolicyRequest = {
  enabled: boolean;
  kind: RewardKind;
  value: number;
  maxDiscountMinorUnits?: number;
  minimumOrderMinorUnits?: number;
  validDays: number;
};
