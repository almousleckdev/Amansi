import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { GiftTermsForm } from "@/lib/promotions/gift-terms-form";

type GiftTermsFieldsProps = { id: string; value: GiftTermsForm; disabled?: boolean; onChange: (value: GiftTermsForm) => void };

export function GiftTermsFields({ id, value, disabled = false, onChange }: GiftTermsFieldsProps) {
  return (
    <>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-amount`}>Coupon (FCFA)</Label>
        <Input id={`${id}-amount`} inputMode="numeric" disabled={disabled} value={value.amount} onChange={(event) => onChange({ ...value, amount: event.target.value.replace(/\D/g, "") })} />
      </div>
      <div className="flex flex-col gap-1.5">
        <Label htmlFor={`${id}-minimum`}>Smallest order (FCFA)</Label>
        <Input id={`${id}-minimum`} inputMode="numeric" disabled={disabled} value={value.minimumOrder} onChange={(event) => onChange({ ...value, minimumOrder: event.target.value.replace(/\D/g, "") })} />
      </div>
    </>
  );
}
