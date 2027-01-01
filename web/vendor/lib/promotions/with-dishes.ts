import { availableKinds } from "./available-kinds";
import type { DishSelection } from "./dish-selection";
import type { PromotionForm } from "./promotion-form";

export function withDishes(form: PromotionForm, selection: DishSelection, itemIds: string[]): PromotionForm {
  const chosen = { ...form, selection, itemIds, maxDiscount: selection === "MENU" ? form.maxDiscount : "" };
  return availableKinds(selection, itemIds).includes(form.kind) ? chosen : { ...chosen, kind: "PERCENTAGE", value: "" };
}
