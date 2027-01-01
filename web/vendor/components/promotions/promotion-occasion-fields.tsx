"use client";

import { useQuery } from "@tanstack/react-query";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { OCCASION_LABELS } from "@/lib/promotions/presentation";
import type { PromotionForm } from "@/lib/promotions/promotion-form";
import type { PromotionOccasion } from "@/lib/promotions/promotion-occasion";
import { FEASTS_KEY, fetchFeasts } from "@/lib/promotions/queries";
import { withFeast } from "@/lib/promotions/with-feast";

type PromotionOccasionFieldsProps = { form: PromotionForm; onChange: (form: PromotionForm) => void };

export function PromotionOccasionFields({ form, onChange }: PromotionOccasionFieldsProps) {
  const feasts = useQuery({ queryKey: FEASTS_KEY, queryFn: fetchFeasts, enabled: form.occasion === "FEAST" });

  return (
    <div className="grid gap-4 sm:grid-cols-2">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="promotion-occasion">Occasion</Label>
        <Select value={form.occasion} onValueChange={(value) => onChange({ ...form, occasion: value as PromotionOccasion, feastId: null })}>
          <SelectTrigger id="promotion-occasion" className="w-full">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {(Object.keys(OCCASION_LABELS) as PromotionOccasion[]).map((occasion) => (
              <SelectItem key={occasion} value={occasion}>
                {OCCASION_LABELS[occasion]}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>
      {form.occasion === "FEAST" ? (
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="promotion-feast">Event</Label>
          <Select
            value={form.feastId ?? ""}
            onValueChange={(id) => {
              const feast = feasts.data?.find((candidate) => candidate.id === id);
              if (feast) onChange(withFeast(form, feast));
            }}
          >
            <SelectTrigger id="promotion-feast" className="w-full">
              <SelectValue placeholder="Choose the event" />
            </SelectTrigger>
            <SelectContent>
              {(feasts.data ?? []).map((feast) => (
                <SelectItem key={feast.id} value={feast.id}>
                  {feast.name}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
      ) : null}
    </div>
  );
}
