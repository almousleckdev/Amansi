"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { REWARD_SIDE_LABELS } from "@/lib/referrals/presentation";
import { REFERRALS_KEY, REWARD_POLICY_KEY, saveRewardPolicy } from "@/lib/referrals/queries";
import type { RewardKind } from "@/lib/referrals/reward-kind";
import type { RewardPolicy } from "@/lib/referrals/reward-policy";
import { formOfPolicy, policyRequestOf, type RewardPolicyForm } from "@/lib/referrals/reward-policy-form";
import type { RewardSide } from "@/lib/referrals/reward-side";
import { ApiError } from "@/types/api-error";

type RewardPolicyDialogProps = { side: RewardSide; policy: RewardPolicy | null; onClose: () => void };

export function RewardPolicyDialog({ side, policy, onClose }: RewardPolicyDialogProps) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState<RewardPolicyForm>(() => formOfPolicy(policy));
  const [problem, setProblem] = useState<string | null>(null);
  const percentage = form.kind === "PERCENTAGE";

  const mutation = useMutation({
    mutationFn: () => saveRewardPolicy(side, policyRequestOf(form)),
    onSuccess: async () => {
      toast.success("Reward saved. Waiting referrals are checked again now.");
      await queryClient.invalidateQueries({ queryKey: REWARD_POLICY_KEY });
      await queryClient.invalidateQueries({ queryKey: REFERRALS_KEY });
      onClose();
    },
    onError: (error) => setProblem(error instanceof ApiError || error instanceof Error ? error.message : "Could not save the reward."),
  });

  function patch(change: Partial<RewardPolicyForm>) {
    setProblem(null);
    setForm((current) => ({ ...current, ...change }));
  }

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            mutation.mutate();
          }}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>Reward: {REWARD_SIDE_LABELS[side].toLowerCase()}</DialogTitle>
            <DialogDescription>
              Each change is a new version. Rewards already given keep the terms they were given with. Naddina pays for these rewards.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="policy-enabled">This side</Label>
            <Select value={form.enabled ? "ON" : "OFF"} onValueChange={(value) => patch({ enabled: value === "ON" })}>
              <SelectTrigger id="policy-enabled" className="w-full">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ON">Gets a reward</SelectItem>
                <SelectItem value="OFF">Gets no reward</SelectItem>
              </SelectContent>
            </Select>
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="policy-kind">The reward is</Label>
              <Select value={form.kind} onValueChange={(value) => patch({ kind: value as RewardKind })}>
                <SelectTrigger id="policy-kind" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="FIXED">A fixed amount</SelectItem>
                  <SelectItem value="PERCENTAGE">A percentage</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="policy-value">{percentage ? "Percentage" : "Amount (FCFA)"}</Label>
              <Input id="policy-value" inputMode="decimal" value={form.value} onChange={(event) => patch({ value: event.target.value })} />
            </div>
          </div>

          <div className="grid gap-4 sm:grid-cols-3">
            {percentage ? (
              <div className="flex flex-col gap-1.5">
                <Label htmlFor="policy-max">Largest discount (FCFA)</Label>
                <Input id="policy-max" inputMode="numeric" placeholder="No limit" value={form.maxDiscount} onChange={(event) => patch({ maxDiscount: event.target.value })} />
              </div>
            ) : null}
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="policy-minimum">Minimum food (FCFA)</Label>
              <Input id="policy-minimum" inputMode="numeric" placeholder="None" value={form.minimumOrder} onChange={(event) => patch({ minimumOrder: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="policy-days">Valid for (days)</Label>
              <Input id="policy-days" inputMode="numeric" value={form.validDays} onChange={(event) => patch({ validDays: event.target.value })} />
            </div>
          </div>

          {problem ? (
            <p role="alert" className="text-sm text-destructive">
              {problem}
            </p>
          ) : null}

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Save reward
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
