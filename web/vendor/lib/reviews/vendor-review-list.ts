import type { VendorReview } from "./vendor-review";
import type { RatingSummary } from "./rating-summary";

export type VendorReviewList = {
  summary: RatingSummary;
  reviews: { items: VendorReview[]; page: number; size: number; total: number };
};
