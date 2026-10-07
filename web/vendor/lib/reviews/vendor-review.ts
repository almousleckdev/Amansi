import type { ReviewReply } from "./review-reply";

export type VendorReview = {
  id: string;
  reviewerName: string;
  reviewerAvatarUrl: string | null;
  locationName: string;
  rating: number;
  comment: string | null;
  createdAt: string;
  hidden: boolean;
  reply: ReviewReply | null;
  reportedByYou: boolean;
};
