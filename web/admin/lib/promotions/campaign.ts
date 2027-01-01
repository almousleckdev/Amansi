import type { CampaignStatus } from "./campaign-status";
import type { GiftTerms } from "./gift-terms";
import type { OfferOwner } from "./offer-owner";

export type Campaign = {
  id: string;
  owner: OfferOwner;
  businessId: string | null;
  businessName: string | null;
  name: string;
  objective: string | null;
  budget: number | null;
  headline: string | null;
  feastId: string | null;
  feastName: string | null;
  coupon: GiftTerms | null;
  validFrom: string;
  validUntil: string;
  status: CampaignStatus;
  promotions: number;
  coupons: number;
  couponsGiven: number;
  uses: number;
  amountGiven: number;
  createdAt: string;
};
