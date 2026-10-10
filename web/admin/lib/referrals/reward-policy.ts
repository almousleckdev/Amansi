import type { RewardKind } from "./reward-kind";
import type { RewardSide } from "./reward-side";

export type RewardPolicy = {
  id: string;
  side: RewardSide;
  version: number;
  enabled: boolean;
  kind: RewardKind;
  value: number;
  maxDiscountMinorUnits: number | null;
  minimumOrderMinorUnits: number | null;
  validDays: number;
  createdBy: string;
  createdAt: string;
};
