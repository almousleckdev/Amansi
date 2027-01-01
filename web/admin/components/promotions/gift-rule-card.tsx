"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { GiftTermsFields } from "@/components/promotions/gift-terms-fields";
import { giftRuleBody, giftRuleForm, giftRuleProblem } from "@/lib/promotions/gift-form";
import type { GiftRule } from "@/lib/promotions/gift-rule";
import { COUPON_GIFTS_KEY, saveGiftRule } from "@/lib/promotions/queries";
import { ApiError } from "@/types/api-error";

const TEXTS = {
  WELCOME: { title: "Welcome coupon", description: "For a customer who has never received an order. Given once." },
  RETURN: { title: "Come back coupon", description: "For a customer whose last delivery was 30 days ago or more. Given once per absence." },
} as const;

export function GiftRuleCard({ rule, canManage }: { rule: GiftRule; canManage: boolean }) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState(() => giftRuleForm(rule));
  const problem = giftRuleProblem(form);
  const { title, description } = TEXTS[rule.reason];
  const changed = JSON.stringify(form) !== JSON.stringify(giftRuleForm(rule));

  const mutation = useMutation({
    mutationFn: (enabled: boolean) => saveGiftRule(rule.reason, giftRuleBody(form, enabled)),
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey: COUPON_GIFTS_KEY });
      toast.success(`${title}: saved.`);
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the coupon."),
  });

  return (
    <form
      aria-label={title}
      className="flex flex-col gap-3 rounded-2xl border bg-card p-4"
      onSubmit={(event) => {
        event.preventDefault();
        mutation.mutate(rule.enabled);
      }}
    >
      <div>
        <h2 className="flex items-center gap-2 text-sm font-semibold">
          {title}
          <Badge variant={rule.enabled ? "default" : "secondary"}>{rule.enabled ? "On" : "Off"}</Badge>
        </h2>
        <p className="text-xs text-muted-foreground">{description}</p>
      </div>
      <div className="grid gap-3 sm:grid-cols-3">
        <GiftTermsFields id={rule.reason} disabled={!canManage} value={form.coupon} onChange={(coupon) => setForm((current) => ({ ...current, coupon }))} />
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${rule.reason}-days`}>Days to use it</Label>
          <Input
            id={`${rule.reason}-days`}
            inputMode="numeric"
            disabled={!canManage}
            value={form.validDays}
            onChange={(event) => setForm((current) => ({ ...current, validDays: event.target.value.replace(/\D/g, "") }))}
          />
        </div>
      </div>
      {canManage ? (
        <div className="flex flex-wrap items-center gap-2">
          <Button type="submit" size="sm" variant="outline" disabled={!changed || problem !== null || mutation.isPending}>
            Save
          </Button>
          <Button
            type="button"
            size="sm"
            variant={rule.enabled ? "ghost" : "default"}
            disabled={problem !== null || mutation.isPending}
            onClick={() => mutation.mutate(!rule.enabled)}
          >
            {rule.enabled ? "Switch off" : "Switch on"}
          </Button>
          {problem ? <p className="text-xs text-muted-foreground">{problem}</p> : null}
        </div>
      ) : null}
    </form>
  );
}
