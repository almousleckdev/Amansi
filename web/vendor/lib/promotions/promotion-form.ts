import type { DishSelection } from "./dish-selection";
import type { PromotionAudience } from "./promotion-audience";
import type { PromotionOccasion } from "./promotion-occasion";
import type { PromotionScope } from "./promotion-scope";
import type { TermsForm } from "./terms-form";

export type PromotionForm = TermsForm & {
  name: string;
  description: string;
  audience: PromotionAudience;
  occasion: PromotionOccasion;
  feastId: string | null;
  scope: PromotionScope;
  locationIds: string[];
  selection: DishSelection;
  itemIds: string[];
  activeDays: string[];
  activeFrom: string;
  activeUntil: string;
  campaignId: string;
  perCustomerLimit: string;
  totalUsageLimit: string;
  totalBudget: string;
};
