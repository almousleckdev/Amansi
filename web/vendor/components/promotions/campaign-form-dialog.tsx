"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { campaignBody, campaignProblem, defaultWindow } from "@/lib/promotions/form";
import { type CampaignForm } from "@/lib/promotions/campaign-form";
import { CAMPAIGNS_KEY, saveOffer } from "@/lib/promotions/queries";
import { ApiError } from "@/types/api-error";

export function CampaignFormDialog({ onClose }: { onClose: () => void }) {
  const queryClient = useQueryClient();
  const [form, setForm] = useState<CampaignForm>(() => ({ name: "", objective: "", budget: "", ...defaultWindow(new Date(), 7) }));
  const problem = campaignProblem(form);

  const mutation = useMutation({
    mutationFn: () => saveOffer("campaigns", campaignBody(form)),
    onSuccess: async () => {
      toast.success("Campaign created.");
      await queryClient.invalidateQueries({ queryKey: CAMPAIGNS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not create the campaign."),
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
            <DialogTitle>New campaign</DialogTitle>
            <DialogDescription>
              A campaign groups your promotions and coupons so you can follow what they cost and switch them all off at once.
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
              <Label htmlFor="campaign-from">Starts</Label>
              <Input id="campaign-from" type="datetime-local" value={form.validFrom} onChange={(event) => change({ validFrom: event.target.value })} />
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="campaign-until">Ends</Label>
              <Input id="campaign-until" type="datetime-local" value={form.validUntil} onChange={(event) => change({ validUntil: event.target.value })} />
            </div>
          </div>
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
              Create
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
