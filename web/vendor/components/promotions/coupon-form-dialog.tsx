"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { DiscountTermsFields } from "@/components/promotions/discount-terms-fields";
import { couponBody, couponProblem, defaultWindow, localInput, valueToInput } from "@/lib/promotions/form";
import { type CouponForm } from "@/lib/promotions/coupon-form";
import { CAMPAIGNS_KEY, COUPONS_KEY, fetchCampaigns, saveOffer } from "@/lib/promotions/queries";
import type { Coupon } from "@/lib/promotions/coupon";
import { ApiError } from "@/types/api-error";

const NO_CAMPAIGN = "NONE";

function formOf(coupon: Coupon | null): CouponForm {
  if (!coupon) {
    return {
      target: "FOOD",
      kind: "FIXED",
      value: "",
      maxDiscount: "",
      minimumOrder: "",
      code: "",
      description: "",
      campaignId: "",
      usageLimitTotal: "",
      usageLimitPerCustomer: "1",
      listed: true,
      ...defaultWindow(),
    };
  }
  return {
    target: coupon.target,
    kind: coupon.kind,
    value: valueToInput(coupon.kind, coupon.value),
    maxDiscount: coupon.maxDiscount === null ? "" : String(coupon.maxDiscount),
    minimumOrder: coupon.minimumOrder === null ? "" : String(coupon.minimumOrder),
    code: coupon.code,
    description: coupon.description ?? "",
    campaignId: coupon.campaignId ?? "",
    usageLimitTotal: coupon.usageLimitTotal === null ? "" : String(coupon.usageLimitTotal),
    usageLimitPerCustomer: coupon.usageLimitPerCustomer === null ? "" : String(coupon.usageLimitPerCustomer),
    listed: coupon.listed,
    validFrom: localInput(coupon.validFrom),
    validUntil: localInput(coupon.validUntil),
  };
}

type CouponFormDialogProps = {
  coupon: Coupon | null;
  onClose: () => void;
};

export function CouponFormDialog({ coupon, onClose }: CouponFormDialogProps) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState(() => formOf(coupon));
  const campaigns = useQuery({
    queryKey: [...CAMPAIGNS_KEY, "live"],
    queryFn: () => fetchCampaigns({ status: "ACTIVE", search: "", page: 0 }),
  });
  const problem = couponProblem(form);

  const mutation = useMutation({
    mutationFn: () => saveOffer("coupons", couponBody(form), coupon?.id),
    onSuccess: async () => {
      toast.success(coupon ? "Coupon saved." : "Saved as a draft. Publish it when you are ready.");
      await queryClient.invalidateQueries({ queryKey: COUPONS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the coupon."),
  });

  function change(patch: Partial<CouponForm>) {
    setForm((current) => ({ ...current, ...patch }));
  }

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent className="max-h-[90vh] overflow-y-auto sm:max-w-2xl">
        <form
          onSubmit={(event) => {
            event.preventDefault();
            mutation.mutate();
          }}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>{coupon ? "Edit the coupon" : "New coupon"}</DialogTitle>
            <DialogDescription>A coupon is a code the customer types at checkout. The discount comes out of your food sales.</DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="coupon-code">Code</Label>
            <Input id="coupon-code" maxLength={20} className="uppercase" value={form.code} onChange={(event) => change({ code: event.target.value })} />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="coupon-description">Description (optional)</Label>
            <Textarea id="coupon-description" rows={2} maxLength={500} value={form.description} onChange={(event) => change({ description: event.target.value })} />
          </div>

          <DiscountTermsFields form={form} idPrefix="coupon" onChange={change} lockedTarget="FOOD" />

          <div className="grid gap-4 sm:grid-cols-3">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="coupon-per-customer">Uses per customer</Label>
              <Input id="coupon-per-customer" inputMode="numeric" placeholder="No limit" value={form.usageLimitPerCustomer} onChange={(event) => change({ usageLimitPerCustomer: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="coupon-total">Uses in total</Label>
              <Input id="coupon-total" inputMode="numeric" placeholder="No limit" value={form.usageLimitTotal} onChange={(event) => change({ usageLimitTotal: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="coupon-campaign">Campaign</Label>
              <Select value={form.campaignId === "" ? NO_CAMPAIGN : form.campaignId} onValueChange={(value) => change({ campaignId: value === NO_CAMPAIGN ? "" : value })}>
                <SelectTrigger id="coupon-campaign" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value={NO_CAMPAIGN}>No campaign</SelectItem>
                  {(campaigns.data?.items ?? []).map((campaign) => (
                    <SelectItem key={campaign.id} value={campaign.id}>
                      {campaign.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          </div>

          <label className="flex items-start gap-2 text-sm">
            <input type="checkbox" className="mt-1" checked={form.listed} onChange={(event) => change({ listed: event.target.checked })} />
            <span>
              Show this code in the app
              <span className="block text-xs text-muted-foreground">
                Customers see it on the restaurant page and at checkout. Leave it off for a code you share yourself.
              </span>
            </span>
          </label>

          {problem ? <p className="text-xs text-muted-foreground">{problem}</p> : null}

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || problem !== null}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {coupon ? "Save" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
