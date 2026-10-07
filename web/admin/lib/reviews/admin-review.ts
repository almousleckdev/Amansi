import type { ReviewReply } from "./review-reply";

export type AdminReview = {
  id: string;
  businessId: string;
  businessName: string;
  locationName: string;
  reviewerName: string;
  rating: number;
  comment: string | null;
  driverRating: number | null;
  driverComment: string | null;
  createdAt: string;
  hidden: boolean;
  hiddenReason: string | null;
  reply: ReviewReply | null;
  openReports: number;
};
