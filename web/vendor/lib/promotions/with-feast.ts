import type { Feast } from "./feast";
import type { PromotionForm } from "./promotion-form";

export function withFeast(form: PromotionForm, feast: Feast): PromotionForm {
  const chosen = { ...form, feastId: feast.id, name: form.name.trim() === "" ? feast.name : form.name };
  if (!feast.startsOn || !feast.endsOn) return chosen;
  const opening = `${feast.startsOn}T00:00`;
  return { ...chosen, validFrom: opening > form.validFrom ? opening : form.validFrom, validUntil: `${feast.endsOn}T23:59` };
}
