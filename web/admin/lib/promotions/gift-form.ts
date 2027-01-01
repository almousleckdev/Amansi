import { optionalNumber } from "./form";
import type { GiftRule } from "./gift-rule";
import type { GiftRuleForm } from "./gift-rule-form";
import type { GiftTerms } from "./gift-terms";
import type { GiftTermsForm } from "./gift-terms-form";

export const LONGEST_GIFT_DAYS = 365;

export function giftTermsForm(terms: GiftTerms | null | undefined): GiftTermsForm {
  return { amount: terms ? String(terms.amount) : "", minimumOrder: terms ? String(terms.minimumOrder) : "" };
}

export function giftTermsProblem(form: GiftTermsForm): string | null {
  const amount = optionalNumber(form.amount);
  const minimumOrder = optionalNumber(form.minimumOrder);
  if (amount === null && minimumOrder === null) return null;
  if (amount === null || minimumOrder === null) return "Enter the coupon amount and the smallest order it is for.";
  if (!(amount > 0)) return "The coupon amount must be more than 0.";
  if (!(minimumOrder >= amount)) return "The smallest order cannot be below the coupon amount.";
  return null;
}

export function giftTermsBody(form: GiftTermsForm): GiftTerms | null {
  const amount = optionalNumber(form.amount);
  const minimumOrder = optionalNumber(form.minimumOrder);
  return amount === null || minimumOrder === null ? null : { amount, minimumOrder };
}

export function giftRuleForm(rule: GiftRule): GiftRuleForm {
  return { coupon: giftTermsForm(rule.coupon), validDays: rule.validDays ? String(rule.validDays) : "" };
}

export function giftRuleProblem(form: GiftRuleForm): string | null {
  const days = optionalNumber(form.validDays);
  if (giftTermsBody(form.coupon) === null || days === null) return "Enter the amount, the smallest order and the number of days.";
  if (!(days >= 1 && days <= LONGEST_GIFT_DAYS)) return `A coupon lasts 1 to ${LONGEST_GIFT_DAYS} days.`;
  return giftTermsProblem(form.coupon);
}

export function giftRuleBody(form: GiftRuleForm, enabled: boolean) {
  return { enabled, coupon: giftTermsBody(form.coupon), validDays: optionalNumber(form.validDays) };
}
