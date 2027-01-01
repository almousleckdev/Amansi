import type { DiscountKind } from "./discount-kind";
import type { TermsForm } from "./terms-form";
import type { PromotionForm } from "./promotion-form";
import type { CouponForm } from "./coupon-form";
import type { CampaignForm } from "./campaign-form";

export function localInput(iso: string): string {
  const date = new Date(iso);
  const offset = date.getTimezoneOffset() * 60_000;
  return new Date(date.getTime() - offset).toISOString().slice(0, 16);
}

export function defaultWindow(now = new Date(), days = 30): { validFrom: string; validUntil: string } {
  return {
    validFrom: localInput(now.toISOString()),
    validUntil: localInput(new Date(now.getTime() + days * 86_400_000).toISOString()),
  };
}

export function toIso(local: string): string {
  return new Date(local).toISOString();
}

const ONE_FREE_DISH = 1;
const HIGHEST_PERCENTAGE = 7_000;

export function valueFromInput(kind: DiscountKind, text: string): number {
  if (kind === "ONE_FREE") return ONE_FREE_DISH;
  const number = Number(text.replace(",", "."));
  return kind === "PERCENTAGE" ? Math.round(number * 100) : Math.round(number);
}

export function valueToInput(kind: DiscountKind, value: number): string {
  return kind === "PERCENTAGE" ? String(value / 100) : String(value);
}

export function optionalNumber(text: string): number | null {
  return text.trim() === "" ? null : Math.round(Number(text.replace(",", ".")));
}

export function termsProblem(form: TermsForm): string | null {
  const value = valueFromInput(form.kind, form.value);
  if (!Number.isFinite(value) || value <= 0) return "Enter the size of the discount.";
  if (form.kind === "PERCENTAGE" && value > HIGHEST_PERCENTAGE) return "A percentage cannot be more than 70.";
  if (form.validFrom === "" || form.validUntil === "") return "Choose when the offer starts and ends.";
  if (new Date(form.validUntil) <= new Date(form.validFrom)) return "The offer must end after it starts.";
  return null;
}

export function termsBody(form: TermsForm) {
  return {
    target: form.target,
    kind: form.kind,
    value: valueFromInput(form.kind, form.value),
    maxDiscount: optionalNumber(form.maxDiscount),
    minimumOrder: optionalNumber(form.minimumOrder),
    validFrom: toIso(form.validFrom),
    validUntil: toIso(form.validUntil),
  };
}

export function promotionProblem(form: PromotionForm): string | null {
  if (form.name.trim() === "") return "Give the promotion a name.";
  if (form.scope === "LOCATIONS" && form.locationIds.length === 0) return "Choose at least one location.";
  if (form.selection !== "MENU" && form.itemIds.length === 0) return "Choose what is on offer.";
  if (form.occasion === "FEAST" && form.feastId === null) return "Choose the event.";
  if ((form.activeFrom === "") !== (form.activeUntil === "")) return "Give both hours, or none.";
  if (form.activeFrom !== "" && form.activeFrom === form.activeUntil) return "The two hours must be different.";
  return termsProblem(form);
}

export function promotionBody(form: PromotionForm) {
  return {
    ...termsBody(form),
    name: form.name.trim(),
    description: form.description.trim() === "" ? null : form.description.trim(),
    audience: form.audience,
    occasion: form.occasion,
    feastId: form.feastId,
    scope: form.scope,
    locationIds: form.scope === "LOCATIONS" ? form.locationIds : [],
    selection: form.selection,
    itemIds: form.itemIds,
    activeDays: form.activeDays.length === 0 ? null : form.activeDays,
    activeFrom: form.activeFrom === "" ? null : form.activeFrom,
    activeUntil: form.activeUntil === "" ? null : form.activeUntil,
    campaignId: form.campaignId === "" ? null : form.campaignId,
    perCustomerLimit: optionalNumber(form.perCustomerLimit),
    totalUsageLimit: optionalNumber(form.totalUsageLimit),
    totalBudget: optionalNumber(form.totalBudget),
  };
}

export function couponProblem(form: CouponForm): string | null {
  if (!/^[A-Za-z0-9]{4,20}$/.test(form.code.trim())) return "A code is 4 to 20 letters and digits, with no spaces.";
  return termsProblem(form);
}

export function couponBody(form: CouponForm) {
  return {
    ...termsBody(form),
    code: form.code.trim().toUpperCase(),
    description: form.description.trim() === "" ? null : form.description.trim(),
    campaignId: form.campaignId === "" ? null : form.campaignId,
    usageLimitTotal: optionalNumber(form.usageLimitTotal),
    usageLimitPerCustomer: optionalNumber(form.usageLimitPerCustomer),
    listed: form.listed,
  };
}

export function campaignProblem(form: CampaignForm): string | null {
  if (form.name.trim() === "") return "Give the campaign a name.";
  if (form.validFrom === "" || form.validUntil === "") return "Choose when the campaign starts and ends.";
  if (new Date(form.validUntil) <= new Date(form.validFrom)) return "The campaign must end after it starts.";
  return null;
}

export function campaignBody(form: CampaignForm) {
  return {
    name: form.name.trim(),
    objective: form.objective.trim() === "" ? null : form.objective.trim(),
    budget: optionalNumber(form.budget),
    validFrom: toIso(form.validFrom),
    validUntil: toIso(form.validUntil),
  };
}
