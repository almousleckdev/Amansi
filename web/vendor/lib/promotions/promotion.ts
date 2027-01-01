import type { OfferStatus } from "./offer-status";
import type { OfferOwner } from "./offer-owner";
import type { DiscountTarget } from "./discount-target";
import type { DiscountKind } from "./discount-kind";
import type { FundingParty } from "./funding-party";
import type { PromotionAudience } from "./promotion-audience";
import type { PromotionCoverage } from "./promotion-coverage";
import type { PromotionOccasion } from "./promotion-occasion";
import type { PromotionScope } from "./promotion-scope";

export type Promotion = OfferTerms & PromotionCoverage & {
  id: string;
  name: string;
  description: string | null;
  scope: PromotionScope;
  locationIds: string[];
  audience: PromotionAudience;
  occasion: PromotionOccasion;
  feastId: string | null;
  perCustomerLimit: number | null;
  totalUsageLimit: number | null;
  totalBudget: number | null;
  priority: number;
};

type OfferTerms = {
  target: DiscountTarget;
  kind: DiscountKind;
  value: number;
  maxDiscount: number | null;
  minimumOrder: number | null;
  funding: FundingParty;
  platformShareBasisPoints: number | null;
  validFrom: string;
  validUntil: string;
  status: OfferStatus;
  rejectionReason: string | null;
  pauseReason: string | null;
  pausedByPlatform: boolean;
  uses: number;
  amountGiven: number;
  createdAt: string;
  owner: OfferOwner;
  businessId: string | null;
  businessName: string | null;
  campaignId: string | null;
};
