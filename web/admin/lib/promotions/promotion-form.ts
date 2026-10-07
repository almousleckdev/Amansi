import type { PromotionAudience } from "./promotion-audience";
import type { TermsForm } from "./terms-form";

export type PromotionForm = TermsForm & {
  name: string;
  description: string;
  audience: PromotionAudience;
  campaignId: string;
  perCustomerLimit: string;
  totalUsageLimit: string;
  totalBudget: string;
};
