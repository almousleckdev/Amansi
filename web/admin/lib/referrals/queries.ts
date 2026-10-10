import { clientFetch } from "@/lib/api/client";
import type { Paged } from "@/lib/promotions/paged";
import { REFERRALS_PAGE_SIZE } from "./presentation";
import type { AdminReferral } from "./admin-referral";
import type { ReferralEvent } from "./referral-event";
import type { ReferralQuery } from "./referral-query";
import type { RewardPolicies } from "./reward-policies";
import type { RewardPolicy } from "./reward-policy";
import type { RewardPolicyRequest } from "./reward-policy-request";
import type { RewardSide } from "./reward-side";

export const REFERRALS_KEY = ["growth", "referrals"] as const;

export const REWARD_POLICY_KEY = ["growth", "referral-reward-policy"] as const;

export function referralsPath(query: ReferralQuery): string {
  const params = new URLSearchParams({ page: String(query.page), size: String(REFERRALS_PAGE_SIZE) });
  if (query.status !== "ALL") params.set("status", query.status);
  return `/api/referrals?${params.toString()}`;
}

export const fetchReferrals = (query: ReferralQuery) => clientFetch<Paged<AdminReferral>>(referralsPath(query));

export const fetchReferralEvents = (referralId: string) =>
  clientFetch<ReferralEvent[]>(`/api/referrals/${encodeURIComponent(referralId)}/events`);

export const rejectReferral = (referralId: string, reason: string) =>
  clientFetch<void>(`/api/referrals/${encodeURIComponent(referralId)}/reject`, { method: "POST", body: { reason } });

export const revokeInvitation = (invitationId: string, reason: string) =>
  clientFetch<void>(`/api/referral-invitations/${encodeURIComponent(invitationId)}/revoke`, { method: "POST", body: { reason } });

export const fetchRewardPolicies = () => clientFetch<RewardPolicies>("/api/referral-reward-policy");

export const saveRewardPolicy = (side: RewardSide, request: RewardPolicyRequest) =>
  clientFetch<RewardPolicy>(`/api/referral-reward-policy/${side}`, { method: "PUT", body: request });
