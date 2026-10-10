import type { ReferralReward } from "./referral-reward";
import type { ReferralStatus } from "./referral-status";

export type AdminReferral = {
  id: string;
  invitationId: string;
  inviterCustomerId: string;
  inviterName: string | null;
  referredCustomerId: string;
  referredName: string | null;
  status: ReferralStatus;
  attachedAt: string;
  registeredAt: string | null;
  qualifyingOrderId: string | null;
  qualifiedAt: string | null;
  rewardedAt: string | null;
  rejectionReason: string | null;
  rewards: ReferralReward[];
};
