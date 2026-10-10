import { formatFcfa, formatPercent } from "@/lib/settings/presentation";
import type { ReferralStatus } from "./referral-status";
import type { RewardCouponState } from "./reward-coupon-state";
import type { RewardKind } from "./reward-kind";
import type { RewardSide } from "./reward-side";

export const REFERRALS_PAGE_SIZE = 20;

export const REFERRAL_STATUS_LABELS: Record<ReferralStatus, string> = {
  PENDING: "Waiting for first order",
  REGISTERED: "First order in progress",
  QUALIFIED: "Qualified, reward waiting",
  REWARDED: "Rewarded",
  REJECTED: "Rejected",
  EXPIRED: "Expired",
};

export const REFERRAL_STATUS_OPTIONS = (Object.keys(REFERRAL_STATUS_LABELS) as ReferralStatus[]).map((value) => ({
  value,
  label: REFERRAL_STATUS_LABELS[value],
}));

export const REWARD_SIDE_LABELS: Record<RewardSide, string> = { INVITER: "The customer who invites", INVITEE: "The friend who joins" };

export const REWARD_COUPON_STATE_LABELS: Record<RewardCouponState, string> = { AVAILABLE: "Available", USED: "Used", EXPIRED: "Expired" };

export function referralStatusVariant(status: ReferralStatus): "default" | "secondary" | "destructive" | "outline" {
  if (status === "REWARDED") return "default";
  if (status === "REJECTED") return "destructive";
  if (status === "PENDING" || status === "EXPIRED") return "outline";
  return "secondary";
}

export function describeReward(
  kind: RewardKind,
  value: number,
  maxDiscount: number | null,
  minimumOrder: number | null,
  validDays?: number,
): string {
  const parts = [kind === "PERCENTAGE" ? `${formatPercent(value)} off` : `${formatFcfa(value)} off`];
  if (kind === "PERCENTAGE" && maxDiscount !== null) parts.push(`up to ${formatFcfa(maxDiscount)}`);
  if (minimumOrder !== null) parts.push(`on orders of ${formatFcfa(minimumOrder)} or more`);
  if (validDays !== undefined) parts.push(`valid for ${validDays} days`);
  return parts.join(", ");
}
