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
import { GiftTermsFields } from "@/components/promotions/gift-terms-fields";
import { campaignBody, campaignProblem } from "@/lib/promotions/campaign-body";
import { defaultWindow, localInput } from "@/lib/promotions/form";
import { giftTermsForm } from "@/lib/promotions/gift-form";
import type { Campaign } from "@/lib/promotions/campaign";
import { type CampaignForm } from "@/lib/promotions/campaign-form";
import { CAMPAIGNS_KEY, FEASTS_KEY, fetchFeasts, saveOffer } from "@/lib/promotions/queries";
import { ApiError } from "@/types/api-error";

const NO_FEAST = "NONE";

function formOf(campaign?: Campaign): CampaignForm {
  if (!campaign) return { name: "", objective: "", budget: "", headline: "", feastId: "", coupon: giftTermsForm(null), ...defaultWindow(new Date(), 7) };
  return {
    name: campaign.name,
    objective: campaign.objective ?? "",
    budget: campaign.budget === null ? "" : String(campaign.budget),
    headline: campaign.headline ?? "",
    feastId: campaign.feastId ?? "",
    coupon: giftTermsForm(campaign.coupon),
    validFrom: localInput(campaign.validFrom),
    validUntil: localInput(campaign.validUntil),
  };
}

export function CampaignFormDialog({ campaign, onClose }: { campaign?: Campaign; onClose: () => void }) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState<CampaignForm>(() => formOf(campaign));
  const { data: feasts } = useQuery({ queryKey: FEASTS_KEY, queryFn: fetchFeasts });
  const problem = campaignProblem(form);

  const mutation = useMutation({
    mutationFn: () => saveOffer("campaigns", campaignBody(form), campaign?.id),
    onSuccess: async () => {
      toast.success(campaign ? "Campaign saved." : "Campaign created.");
      await queryClient.invalidateQueries({ queryKey: CAMPAIGNS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the campaign."),
  });

  function change(patch: Partial<CampaignForm>) {
    setForm((current) => ({ ...current, ...patch }));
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
            <DialogTitle>{campaign ? `Edit ${campaign.name}` : "New campaign"}</DialogTitle>
            <DialogDescription>
              A campaign groups promotions and coupons so you can follow what they cost and switch them all off at once.
            </DialogDescription>
          </DialogHeader>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="campaign-name">Name</Label>
            <Input id="campaign-name" maxLength={120} value={form.name} onChange={(event) => change({ name: event.target.value })} />
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="campaign-objective">Goal (optional)</Label>
            <Textarea id="campaign-objective" rows={2} maxLength={500} value={form.objective} onChange={(event) => change({ objective: event.target.value })} />
          </div>
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="campaign-feast">Event (optional)</Label>
              <Select value={form.feastId || NO_FEAST} onValueChange={(next) => change({ feastId: next === NO_FEAST ? "" : next })}>
                <SelectTrigger id="campaign-feast" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value={NO_FEAST}>No event</SelectItem>
                  {(feasts ?? []).map((feast) => (
                    <SelectItem key={feast.id} value={feast.id}>
                      {feast.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="campaign-headline">Title customers see (optional)</Label>
              <Input id="campaign-headline" maxLength={60} value={form.headline} onChange={(event) => change({ headline: event.target.value })} />
            </div>
          </div>
          <p className="text-xs text-muted-foreground">
            With a title, customers see a banner on their home screen while the campaign is live and a restaurant near them has a promotion for this event.
          </p>
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="campaign-from">Starts</Label>
              <Input id="campaign-from" type="datetime-local" value={form.validFrom} onChange={(event) => change({ validFrom: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="campaign-until">Ends</Label>
              <Input id="campaign-until" type="datetime-local" value={form.validUntil} onChange={(event) => change({ validUntil: event.target.value })} />
            </div>
          </div>
          <div className="grid gap-4 sm:grid-cols-2">
            <GiftTermsFields id="campaign-coupon" value={form.coupon} onChange={(coupon) => change({ coupon })} />
          </div>
          <p className="text-xs text-muted-foreground">
            With a coupon, each customer with a restaurant nearby receives one when they open the app. It ends with the campaign, and counts in the monthly coupon budget. It stops by itself when either budget is reached.
          </p>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="campaign-budget">Budget (FCFA, optional)</Label>
            <Input id="campaign-budget" inputMode="numeric" value={form.budget} onChange={(event) => change({ budget: event.target.value })} />
          </div>
          {problem ? <p className="text-xs text-muted-foreground">{problem}</p> : null}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || problem !== null}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              {campaign ? "Save" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
