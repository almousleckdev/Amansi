import type { DiscountKind } from "./discount-kind";
import type { DiscountTarget } from "./discount-target";

export type TermsForm = {
  target: DiscountTarget;
  kind: DiscountKind;
  value: string;
  maxDiscount: string;
  minimumOrder: string;
  validFrom: string;
  validUntil: string;
};
