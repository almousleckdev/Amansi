import { defaultWindow, localInput, valueToInput } from "./form";
import type { Promotion } from "./promotion";
import type { PromotionForm } from "./promotion-form";

export function promotionFormOf(promotion: Promotion | null): PromotionForm {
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
      occasion: "OTHER",
      feastId: null,
      scope: "BUSINESS",
      locationIds: [],
      selection: "MENU",
      itemIds: [],
      activeDays: [],
      activeFrom: "",
      activeUntil: "",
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
    occasion: promotion.occasion,
    feastId: promotion.feastId,
    scope: promotion.scope === "LOCATIONS" ? "LOCATIONS" : "BUSINESS",
    locationIds: promotion.locationIds,
    selection: promotion.selection,
    itemIds: promotion.itemIds,
    activeDays: promotion.activeDays ?? [],
    activeFrom: promotion.activeFrom?.slice(0, 5) ?? "",
    activeUntil: promotion.activeUntil?.slice(0, 5) ?? "",
    campaignId: promotion.campaignId ?? "",
    perCustomerLimit: promotion.perCustomerLimit === null ? "" : String(promotion.perCustomerLimit),
    totalUsageLimit: promotion.totalUsageLimit === null ? "" : String(promotion.totalUsageLimit),
    totalBudget: promotion.totalBudget === null ? "" : String(promotion.totalBudget),
    validFrom: localInput(promotion.validFrom),
    validUntil: localInput(promotion.validUntil),
  };
}
