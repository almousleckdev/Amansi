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
import { defaultWindow, localInput, promotionBody, promotionProblem, valueToInput } from "@/lib/promotions/form";
import { type PromotionForm } from "@/lib/promotions/promotion-form";
import { CAMPAIGNS_KEY, PROMOTIONS_KEY, fetchCampaigns, saveOffer } from "@/lib/promotions/queries";
import { LOCATIONS_KEY, fetchLocations } from "@/lib/restaurant/queries";
import type { Promotion } from "@/lib/promotions/promotion";
import type { PromotionAudience } from "@/lib/promotions/promotion-audience";
import type { PromotionScope } from "@/lib/promotions/promotion-scope";
import { ApiError } from "@/types/api-error";

const NO_CAMPAIGN = "NONE";

function formOf(promotion: Promotion | null): PromotionForm {
  if (!promotion) {
    return {
      target: "FOOD",
      kind: "PERCENTAGE",
      value: "",
      maxDiscount: "",
      minimumOrder: "",
      name: "",
      description: "",
      audience: "EVERYONE",
      scope: "BUSINESS",
      locationIds: [],
      campaignId: "",
      perCustomerLimit: "",
      totalUsageLimit: "",
      totalBudget: "",
      ...defaultWindow(),
    };
  }
  return {
    target: promotion.target,
    kind: promotion.kind,
    value: valueToInput(promotion.kind, promotion.value),
    maxDiscount: promotion.maxDiscount === null ? "" : String(promotion.maxDiscount),
    minimumOrder: promotion.minimumOrder === null ? "" : String(promotion.minimumOrder),
    name: promotion.name,
    description: promotion.description ?? "",
    audience: promotion.audience,
    scope: promotion.scope === "LOCATIONS" ? "LOCATIONS" : "BUSINESS",
    locationIds: promotion.locationIds,
    campaignId: promotion.campaignId ?? "",
    perCustomerLimit: promotion.perCustomerLimit === null ? "" : String(promotion.perCustomerLimit),
    totalUsageLimit: promotion.totalUsageLimit === null ? "" : String(promotion.totalUsageLimit),
    totalBudget: promotion.totalBudget === null ? "" : String(promotion.totalBudget),
    validFrom: localInput(promotion.validFrom),
    validUntil: localInput(promotion.validUntil),
  };
}

type PromotionFormDialogProps = {
  promotion: Promotion | null;
  onClose: () => void;
};

export function PromotionFormDialog({ promotion, onClose }: PromotionFormDialogProps) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState(() => formOf(promotion));
  const campaigns = useQuery({
    queryKey: [...CAMPAIGNS_KEY, "live"],
    queryFn: () => fetchCampaigns({ status: "ACTIVE", search: "", page: 0 }),
  });
  const locations = useQuery({ queryKey: LOCATIONS_KEY, queryFn: fetchLocations });
  const problem = promotionProblem(form);

  const mutation = useMutation({
    mutationFn: () => saveOffer("promotions", promotionBody(form), promotion?.id),
    onSuccess: async () => {
      toast.success(promotion ? "Promotion saved." : "Saved as a draft. Publish it when you are ready.");
      await queryClient.invalidateQueries({ queryKey: PROMOTIONS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the promotion."),
  });

  function change(patch: Partial<PromotionForm>) {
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
            <DialogTitle>{promotion ? "Edit the promotion" : "New promotion"}</DialogTitle>
            <DialogDescription>
              A promotion applies by itself when an order qualifies. The discount comes out of your food sales.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="promotion-name">Name customers see</Label>
            <Input id="promotion-name" maxLength={120} value={form.name} onChange={(event) => change({ name: event.target.value })} />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="promotion-description">Description (optional)</Label>
            <Textarea id="promotion-description" rows={2} maxLength={500} value={form.description} onChange={(event) => change({ description: event.target.value })} />
          </div>

          <DiscountTermsFields form={form} idPrefix="promotion" onChange={change} lockedTarget="FOOD" />

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="promotion-audience">Who gets it</Label>
              <Select value={form.audience} onValueChange={(value) => change({ audience: value as PromotionAudience })}>
                <SelectTrigger id="promotion-audience" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="EVERYONE">Everyone</SelectItem>
                  <SelectItem value="NEW_CUSTOMERS">New customers only</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="promotion-scope">Where it applies</Label>
              <Select value={form.scope} onValueChange={(value) => change({ scope: value as PromotionScope })}>
                <SelectTrigger id="promotion-scope" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="BUSINESS">All my locations</SelectItem>
                  <SelectItem value="LOCATIONS">Some locations</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>

          {form.scope === "LOCATIONS" ? (
            <fieldset className="flex flex-col gap-2">
              <legend className="text-sm font-medium">Locations</legend>
              {(locations.data ?? []).map((location) => (
                <label key={location.id} className="flex items-center gap-2 text-sm">
                  <input
                    type="checkbox"
                    checked={form.locationIds.includes(location.id)}
                    onChange={(event) =>
                      change({
                        locationIds: event.target.checked
                          ? [...form.locationIds, location.id]
                          : form.locationIds.filter((id) => id !== location.id),
                      })
                    }
                  />
                  {location.name}
                </label>
              ))}
            </fieldset>
          ) : null}

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="promotion-campaign">Campaign</Label>
            <Select value={form.campaignId === "" ? NO_CAMPAIGN : form.campaignId} onValueChange={(value) => change({ campaignId: value === NO_CAMPAIGN ? "" : value })}>
              <SelectTrigger id="promotion-campaign" className="w-full sm:w-72">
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

          <div className="grid gap-4 sm:grid-cols-3">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="promotion-per-customer">Uses per customer</Label>
              <Input id="promotion-per-customer" inputMode="numeric" placeholder="No limit" value={form.perCustomerLimit} onChange={(event) => change({ perCustomerLimit: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="promotion-total">Uses in total</Label>
              <Input id="promotion-total" inputMode="numeric" placeholder="No limit" value={form.totalUsageLimit} onChange={(event) => change({ totalUsageLimit: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="promotion-budget">Budget (FCFA)</Label>
              <Input id="promotion-budget" inputMode="numeric" placeholder="No limit" value={form.totalBudget} onChange={(event) => change({ totalBudget: event.target.value })} />
            </div>
          </div>

          {problem ? <p className="text-xs text-muted-foreground">{problem}</p> : null}

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || problem !== null}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {promotion ? "Save" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
