"use client";

import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { PromotionForm } from "@/lib/promotions/promotion-form";
import { DAYS_OF_WEEK, DAY_LABELS } from "@/lib/validation/registration-schema";

type PromotionHoursFieldsProps = { form: PromotionForm; onChange: (patch: Partial<PromotionForm>) => void };

export function PromotionHoursFields({ form, onChange }: PromotionHoursFieldsProps) {
  return (
    <div className="flex flex-col gap-3">
      <fieldset className="flex flex-col gap-2">
        <legend className="text-sm font-medium">Days (every day when none is chosen)</legend>
        <div className="flex flex-wrap gap-x-4 gap-y-2">
          {DAYS_OF_WEEK.map((day) => (
            <label key={day} className="flex items-center gap-2 text-sm">
              <input
                type="checkbox"
                checked={form.activeDays.includes(day)}
                onChange={(event) =>
                  onChange({ activeDays: event.target.checked ? [...form.activeDays, day] : form.activeDays.filter((chosen) => chosen !== day) })
                }
              />
              {DAY_LABELS[day]}
            </label>
          ))}
        </div>
      </fieldset>
      <div className="grid gap-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="promotion-active-from">From (empty for the whole day)</Label>
          <Input id="promotion-active-from" type="time" value={form.activeFrom} onChange={(event) => onChange({ activeFrom: event.target.value })} />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="promotion-active-until">Until</Label>
          <Input id="promotion-active-until" type="time" value={form.activeUntil} onChange={(event) => onChange({ activeUntil: event.target.value })} />
        </div>
      </div>
    </div>
  );
}
