"use client";

import { Button } from "@/components/ui/button";
import { REWARD_COUPON_STATE_LABELS, REWARD_SIDE_LABELS, describeReward } from "@/lib/referrals/presentation";
import type { AdminReferral } from "@/lib/referrals/admin-referral";
import { ReferralStatusBadge } from "./referral-status-badge";

const OPEN = new Set(["PENDING", "REGISTERED", "QUALIFIED"]);

type ReferralCardProps = { referral: AdminReferral; canManage: boolean; onDetails: () => void; onReject: () => void };

export function ReferralCard({ referral, canManage, onDetails, onReject }: ReferralCardProps) {
  return (
    <li className="flex flex-col gap-2 rounded-2xl border bg-card p-4">
      <header className="flex flex-wrap items-center gap-2">
        <h3 className="text-sm font-semibold">
          {referral.inviterName ?? "A customer"} invited {referral.referredName ?? "a friend"}
        </h3>
        <ReferralStatusBadge status={referral.status} />
        <span className="ml-auto text-xs text-muted-foreground">{new Date(referral.attachedAt).toLocaleDateString()}</span>
      </header>
      {referral.rejectionReason ? (
        <p className="rounded-xl border border-destructive/30 bg-destructive/5 p-3 text-sm">Rejected: {referral.rejectionReason}</p>
      ) : null}
      {referral.rewards.length > 0 ? (
        <ul className="flex flex-col gap-1 text-xs text-muted-foreground">
          {referral.rewards.map((reward) => (
            <li key={reward.id}>
              {REWARD_SIDE_LABELS[reward.side]}: <span className="font-mono text-foreground">{reward.code}</span>
              {reward.kind ? `, ${describeReward(reward.kind, reward.value, reward.maxDiscountMinorUnits, reward.minimumOrderMinorUnits)}` : ""}
              {reward.state ? ` (${REWARD_COUPON_STATE_LABELS[reward.state].toLowerCase()})` : ""}
            </li>
          ))}
        </ul>
      ) : null}
      <div className="flex flex-wrap gap-2">
        <Button type="button" size="sm" variant="outline" onClick={onDetails}>
          History
        </Button>
        {canManage && OPEN.has(referral.status) ? (
          <Button type="button" size="sm" variant="destructive" onClick={onReject}>
            Reject
          </Button>
        ) : null}
      </div>
    </li>
  );
}
