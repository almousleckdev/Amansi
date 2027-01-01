"use client";

import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { SIMPLE_KINDS } from "@/lib/promotions/available-kinds";
import type { TermsForm } from "@/lib/promotions/terms-form";
import { KIND_LABELS, TARGET_LABELS } from "@/lib/promotions/presentation";
import type { DiscountKind } from "@/lib/promotions/discount-kind";
import type { DiscountTarget } from "@/lib/promotions/discount-target";

type DiscountTermsFieldsProps = {
  form: TermsForm;
  idPrefix: string;
  onChange: (patch: Partial<TermsForm>) => void;
  lockedTarget?: DiscountTarget;
  kinds?: DiscountKind[];
  hasLargestDiscount?: boolean;
};

export function DiscountTermsFields({
  form,
  idPrefix,
  onChange,
  lockedTarget,
  kinds = SIMPLE_KINDS,
  hasLargestDiscount = true,
}: DiscountTermsFieldsProps) {
  const valueLabel = form.kind === "PERCENTAGE" ? "Percentage" : form.kind === "SET_PRICE" ? "Price of the menu (FCFA)" : "Amount (FCFA)";

  return (
    <>
      <div className="grid gap-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${idPrefix}-target`}>The discount applies to</Label>
          <Select value={lockedTarget ?? form.target} onValueChange={(value) => onChange({ target: value as DiscountTarget })} disabled={lockedTarget !== undefined}>
            <SelectTrigger id={`${idPrefix}-target`} className="w-full">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {(Object.keys(TARGET_LABELS) as DiscountTarget[]).map((target) => (
                <SelectItem key={target} value={target}>
                  {TARGET_LABELS[target]}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${idPrefix}-kind`}>The discount is</Label>
          <Select value={form.kind} onValueChange={(value) => onChange({ kind: value as DiscountKind, value: "" })}>
            <SelectTrigger id={`${idPrefix}-kind`} className="w-full">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {kinds.map((kind) => (
                <SelectItem key={kind} value={kind}>
                  {KIND_LABELS[kind]}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        {form.kind === "ONE_FREE" ? null : (
          <div className="flex flex-col gap-1.5">
            <Label htmlFor={`${idPrefix}-value`}>{valueLabel}</Label>
            <Input id={`${idPrefix}-value`} inputMode="decimal" value={form.value} onChange={(event) => onChange({ value: event.target.value })} />
          </div>
        )}
        {hasLargestDiscount ? (
          <div className="flex flex-col gap-1.5">
            <Label htmlFor={`${idPrefix}-max`}>Largest discount (FCFA)</Label>
            <Input id={`${idPrefix}-max`} inputMode="numeric" placeholder="No limit" value={form.maxDiscount} onChange={(event) => onChange({ maxDiscount: event.target.value })} />
          </div>
        ) : null}
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${idPrefix}-minimum`}>Minimum food (FCFA)</Label>
          <Input id={`${idPrefix}-minimum`} inputMode="numeric" placeholder="None" value={form.minimumOrder} onChange={(event) => onChange({ minimumOrder: event.target.value })} />
        </div>
      </div>

      {form.kind === "ONE_FREE" ? <p className="text-xs text-muted-foreground">For two of the same dish, the cheaper one is free, options included.</p> : null}
      {form.kind === "SET_PRICE" ? <p className="text-xs text-muted-foreground">One of each chosen dish. The customer still pays for paid options.</p> : null}

      <div className="grid gap-4 sm:grid-cols-2">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${idPrefix}-from`}>Starts</Label>
          <Input id={`${idPrefix}-from`} type="datetime-local" value={form.validFrom} onChange={(event) => onChange({ validFrom: event.target.value })} />
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor={`${idPrefix}-until`}>Ends</Label>
          <Input id={`${idPrefix}-until`} type="datetime-local" value={form.validUntil} onChange={(event) => onChange({ validUntil: event.target.value })} />
        </div>
      </div>
    </>
  );
}
