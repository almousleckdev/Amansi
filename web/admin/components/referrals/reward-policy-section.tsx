"use client";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Skeleton } from "@/components/ui/skeleton";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { fetchRewardPolicies, REWARD_POLICY_KEY } from "@/lib/referrals/queries";
import type { RewardSide } from "@/lib/referrals/reward-side";
import { ApiError } from "@/types/api-error";
import { RewardPolicyCard } from "./reward-policy-card";
import { RewardPolicyDialog } from "./reward-policy-dialog";

export function RewardPolicySection() {
  const { can } = useAuth();
  const [editing, setEditing] = useState<RewardSide | null>(null);
  const { data, isLoading, isError, error, refetch } = useQuery({ queryKey: REWARD_POLICY_KEY, queryFn: fetchRewardPolicies });

  if (isLoading) return <Skeleton className="h-32 w-full rounded-2xl" />;
  if (isError) return <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />;
  const policies = data ?? { inviter: null, invitee: null };
  const incomplete = policies.inviter === null || policies.invitee === null;

  return (
    <div className="flex flex-col gap-3">
      {incomplete ? (
        <p role="status" className="rounded-xl border border-dashed p-3 text-sm text-muted-foreground">
          No reward is given until both sides are set. If a side should get nothing, set it and turn it off.
        </p>
      ) : null}
      <div className="grid gap-3 md:grid-cols-2">
        <RewardPolicyCard side="INVITER" policy={policies.inviter} canManage={can("REFERRAL_MANAGE")} onEdit={() => setEditing("INVITER")} />
        <RewardPolicyCard side="INVITEE" policy={policies.invitee} canManage={can("REFERRAL_MANAGE")} onEdit={() => setEditing("INVITEE")} />
      </div>
      {editing ? (
        <RewardPolicyDialog
          key={editing}
          side={editing}
          policy={editing === "INVITER" ? policies.inviter : policies.invitee}
          onClose={() => setEditing(null)}
        />
      ) : null}
    </div>
  );
}
