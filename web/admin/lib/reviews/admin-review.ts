import type { ReviewKind } from "./review-kind";
import type { ReviewReply } from "./review-reply";
import type { VisitMarks } from "./visit-marks";

export type AdminReview = {
  id: string;
  businessId: string;
  businessName: string;
  locationName: string;
  reviewerName: string;
  rating: number;
  kind: ReviewKind;
  marks: VisitMarks | null;
  comment: string | null;
  driverRating: number | null;
  driverComment: string | null;
  createdAt: string;
  hidden: boolean;
  hiddenReason: string | null;
  reply: ReviewReply | null;
  openReports: number;
};
