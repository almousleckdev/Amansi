import type { OfferStatus } from "./offer-status";
import type { OfferOwner } from "./offer-owner";
import type { DiscountTarget } from "./discount-target";
import type { DiscountKind } from "./discount-kind";
import type { FundingParty } from "./funding-party";

export type Coupon = OfferTerms & {
  id: string;
  code: string;
  description: string | null;
  usageLimitTotal: number | null;
  usageLimitPerCustomer: number | null;
  listed: boolean;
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
