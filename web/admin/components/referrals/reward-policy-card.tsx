"use client";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { REWARD_SIDE_LABELS, describeReward } from "@/lib/referrals/presentation";
import type { RewardPolicy } from "@/lib/referrals/reward-policy";
import type { RewardSide } from "@/lib/referrals/reward-side";

type RewardPolicyCardProps = { side: RewardSide; policy: RewardPolicy | null; canManage: boolean; onEdit: () => void };

export function RewardPolicyCard({ side, policy, canManage, onEdit }: RewardPolicyCardProps) {
  return (
    <section className="flex flex-col gap-2 rounded-2xl border bg-card p-4" aria-label={REWARD_SIDE_LABELS[side]}>
      <header className="flex items-center gap-2">
        <h3 className="text-sm font-semibold">{REWARD_SIDE_LABELS[side]}</h3>
        {policy === null ? (
          <Badge variant="destructive">Not set</Badge>
        ) : policy.enabled ? (
          <Badge>On</Badge>
        ) : (
          <Badge variant="outline">Off</Badge>
        )}
        {policy ? <span className="ml-auto text-xs text-muted-foreground">Version {policy.version}</span> : null}
      </header>
      {policy ? (
        <p className="text-sm">
          {policy.enabled
            ? describeReward(policy.kind, policy.value, policy.maxDiscountMinorUnits, policy.minimumOrderMinorUnits, policy.validDays)
            : "No reward is given to this side."}
        </p>
      ) : (
        <p className="text-sm text-muted-foreground">Choose the reward, or turn this side off on purpose.</p>
      )}
      {canManage ? (
        <div>
          <Button type="button" size="sm" variant="outline" onClick={onEdit}>
            {policy ? "Change" : "Set up"}
          </Button>
        </div>
      ) : null}
    </section>
  );
}
