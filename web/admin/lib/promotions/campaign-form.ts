import type { GiftTermsForm } from "./gift-terms-form";

export type CampaignForm = {
  name: string;
  objective: string;
  budget: string;
  headline: string;
  feastId: string;
  coupon: GiftTermsForm;
  validFrom: string;
  validUntil: string;
};
