import type { TermsForm } from "./terms-form";

export type CouponForm = TermsForm & {
  code: string;
  description: string;
  campaignId: string;
  usageLimitTotal: string;
  usageLimitPerCustomer: string;
  listed: boolean;
};
