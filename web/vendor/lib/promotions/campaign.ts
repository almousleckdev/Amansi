import type { CampaignStatus } from "./campaign-status";
import type { OfferOwner } from "./offer-owner";

export type Campaign = {
  id: string;
  owner: OfferOwner;
  businessId: string | null;
  businessName: string | null;
  name: string;
  objective: string | null;
  budget: number | null;
  validFrom: string;
  validUntil: string;
  status: CampaignStatus;
  pausedByPlatform: boolean;
  promotions: number;
  coupons: number;
  uses: number;
  amountGiven: number;
  createdAt: string;
};
