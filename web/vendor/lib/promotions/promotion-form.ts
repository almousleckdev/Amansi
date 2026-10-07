import type { PromotionAudience } from "./promotion-audience";
import type { PromotionScope } from "./promotion-scope";
import type { TermsForm } from "./terms-form";

export type PromotionForm = TermsForm & {
  name: string;
  description: string;
  audience: PromotionAudience;
  scope: PromotionScope;
  locationIds: string[];
  campaignId: string;
  perCustomerLimit: string;
  totalUsageLimit: string;
  totalBudget: string;
};
