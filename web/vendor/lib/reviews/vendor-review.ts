import type { ReviewKind } from "./review-kind";
import type { ReviewReply } from "./review-reply";
import type { VisitMarks } from "./visit-marks";

export type VendorReview = {
  id: string;
  reviewerName: string;
  reviewerAvatarUrl: string | null;
  locationName: string;
  rating: number;
  kind: ReviewKind;
  marks: VisitMarks | null;
  comment: string | null;
  createdAt: string;
  hidden: boolean;
  reply: ReviewReply | null;
  reportedByYou: boolean;
};
